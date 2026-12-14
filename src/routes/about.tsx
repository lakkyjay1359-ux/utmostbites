import { createFileRoute } from "@tanstack/react-router";
import { BUSINESS, telHref } from "@/lib/site";

export const Route = createFileRoute("/about")({
  head: () => ({
    meta: [
      { property: "og:url", content: "https://utmostbites.shop/about" },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
      { title: "About — Utmost Bites Fast Arrivals" },
      { name: "description", content: "A Yala Town fast-food cafe serving fresh Kenyan favourites since 2024." },
      { property: "og:title", content: "About Utmost Bites" },
      { property: "og:description", content: "Fuel for the Yala Hustle since 2024." },
    ],
    links: [{ rel: "canonical", href: "https://utmostbites.shop/about" }],
  }),
  component: () => (
    <div className="mx-auto max-w-3xl px-4 py-16">
      <h1 className="text-4xl font-bold text-gold">About Us</h1>
      <p className="mt-2 font-script text-2xl text-primary">{BUSINESS.tagline}</p>
      <p className="mt-6 leading-relaxed text-foreground/90">
        Utmost Bites Fast Arrivals opened in {BUSINESS.established} in {BUSINESS.location}, with a simple aim: to serve good food that is fresh, filling and affordable, without keeping you waiting.
      </p>
      <p className="mt-4 leading-relaxed text-foreground/90">
        Life in Yala moves fast. Students have classes to get to, traders have customers to serve, riders have trips to make and workers have only a short break. Everyone deserves a proper bite, however busy the day gets.
      </p>
      <h2 className="mt-10 text-2xl font-bold text-gold">What We Serve</h2>
      <p className="mt-4 leading-relaxed text-foreground/90">
        Start your morning with soft chapati, mahamri, samosas or a loaded smocha. When hunger hits later, enjoy our fried chicken or cool down with a smoothie. Cooking at home? Pick up our ready-to-cook chicken and save yourself the preparation. Our Morning and Evening Combos bring favourites together at a friendly price.
      </p>
      <h2 className="mt-10 text-2xl font-bold text-gold">Order Your Way</h2>
      <p className="mt-4 leading-relaxed text-foreground/90">
        Visit us in Yala Town, or order online for pickup or delivery. Delivery is free within Yala, and you can pay with M-Pesa or cash.
      </p>
      <h2 className="mt-10 text-2xl font-bold text-gold">What We Stand For</h2>
      <ul className="mt-4 list-disc space-y-2 pl-5 leading-relaxed text-foreground/90">
        <li><strong>Freshness:</strong> food prepared with care.</li>
        <li><strong>Speed:</strong> quick service that respects your time.</li>
        <li><strong>Affordability:</strong> tasty meals that are kind to your pocket.</li>
        <li><strong>Reliability:</strong> quality you can count on, every visit and every order.</li>
        <li><strong>Community:</strong> we are proud to serve the people of Yala.</li>
      </ul>
      <h2 className="mt-10 text-2xl font-bold text-gold">Visit or Call Us</h2>
      <p className="mt-4 leading-relaxed text-foreground/90">
        {BUSINESS.location}
        <br />
        Phone: <a href={telHref} className="text-primary underline">{BUSINESS.phoneDisplay}</a>
      </p>
      <p className="mt-8 font-script text-2xl text-primary">Utmost Bites: fresh food, fast, for the people of Yala.</p>
    </div>
  ),
});
