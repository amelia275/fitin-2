<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;

class LinkPreviewService
{
    /**
     * Ambil metadata produk dari halaman e-commerce.
     * Bisa gagal bila situs memblokir bot/JS — UI tetap bisa input manual.
     *
     * @return array{name: ?string, price: ?int, image_url: ?string, description: ?string, source_url: string, site: string}|null
     */
    public function fetch(string $url): ?array
    {
        if (! $this->isSafeUrl($url)) {
            return null;
        }

        try {
            $response = Http::withHeaders([
                'User-Agent' => 'Mozilla/5.0 (compatible; FitInLinkPreview/1.0)',
                'Accept' => 'text/html,application/xhtml+xml',
            ])->timeout(8)->get($url)->throw();

            return $this->parse($response->body(), $url);
        } catch (\Throwable) {
            return null;
        }
    }

    /** Unduh gambar produk untuk disimpan privat di server. */
    public function fetchImage(string $url): ?string
    {
        if (! $this->isSafeUrl($url)) {
            return null;
        }

        try {
            $response = Http::withHeaders([
                'User-Agent' => 'Mozilla/5.0 (compatible; FitInLinkPreview/1.0)',
            ])->timeout(8)->get($url)->throw();

            $contentType = strtolower((string) $response->header('Content-Type'));
            if (! str_starts_with($contentType, 'image/')) {
                return null;
            }

            return $response->body();
        } catch (\Throwable) {
            return null;
        }
    }

    private function isSafeUrl(string $url): bool
    {
        $parts = parse_url($url);
        if (! is_array($parts) || ! isset($parts['scheme'], $parts['host'])) {
            return false;
        }
        if (! in_array(strtolower((string) $parts['scheme']), ['http', 'https'], true)) {
            return false;
        }

        $host = strtolower((string) $parts['host']);
        foreach (['localhost', '.local', '.internal', '127.', '169.254.'] as $blocked) {
            if (str_contains($host, $blocked)) {
                return false;
            }
        }
        if (str_starts_with($host, '10.') || str_starts_with($host, '192.168.')) {
            return false;
        }
        if (preg_match('/^172\.(1[6-9]|2\d|3[01])\./', $host) === 1) {
            return false;
        }
        if (filter_var($host, FILTER_VALIDATE_IP) !== false) {
            $flags = FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE;

            return filter_var($host, FILTER_VALIDATE_IP, $flags) !== false;
        }

        return true;
    }

    /** @return array{name: ?string, price: ?int, image_url: ?string, description: ?string, source_url: string, site: string} */
    private function parse(string $html, string $url): array
    {
        $meta = [];
        $document = new \DOMDocument;
        $previous = libxml_use_internal_errors(true);
        $document->loadHTML(mb_convert_encoding($html, 'HTML-ENTITIES', 'UTF-8'));
        libxml_clear_errors();
        libxml_use_internal_errors($previous);

        foreach ($document->getElementsByTagName('meta') as $node) {
            $key = strtolower($node->getAttribute('property') ?: $node->getAttribute('name'));
            $content = trim($node->getAttribute('content'));
            if ($key !== '' && $content !== '') {
                $meta[$key] = $content;
            }
        }

        $name = $meta['og:title'] ?? $meta['twitter:title'] ?? null;
        $image = $meta['og:image'] ?? $meta['twitter:image'] ?? null;
        $description = $meta['og:description'] ?? $meta['description'] ?? null;

        $rawPrice = $meta['product:price:amount'] ?? $meta['og:price:amount'] ?? null;
        if ($rawPrice === null && preg_match('/"price"\s*:\s*"?([0-9]+(?:\.[0-9]+)?)"?/i', $html, $matches) === 1) {
            $rawPrice = $matches[1];
        }
        $price = $rawPrice !== null && is_numeric($rawPrice)
            ? (int) round((float) $rawPrice)
            : null;

        return [
            'name' => $name !== null ? mb_substr($name, 0, 255) : null,
            'price' => $price,
            'image_url' => $image,
            'description' => $description !== null ? mb_substr($description, 0, 500) : null,
            'source_url' => $url,
            'site' => (string) (parse_url($url, PHP_URL_HOST) ?? ''),
        ];
    }
}
