# Contributing to OpenMicOps

Thanks for your interest in contributing! Whether you're a musician, comedian, developer, designer, or just someone who loves live performance — we're glad you're here.

## Getting Started

### Prerequisites

- Node.js 18+
- npm or pnpm
- A Supabase account (free tier works)

### Local Setup

1. Fork and clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/openmicops.git
   cd openmicops
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Set up environment variables:
   ```bash
   cp .env.example .env.local
   ```
   Fill in your Supabase credentials (URL, anon key, etc.)

4. Start the development server:
   ```bash
   npm run dev
   ```

5. Open [http://localhost:3000](http://localhost:3000)

## How to Contribute

### Reporting Bugs

Open an issue with:
- A clear title describing the bug
- Steps to reproduce
- Expected vs actual behavior
- Browser/device info if relevant

### Suggesting Features

Open an issue describing:
- The problem you're trying to solve
- Your proposed solution
- Any alternatives you've considered

### Submitting Code

1. Create a feature branch from `main`:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Make your changes in small, focused commits

3. Ensure your code:
   - Follows the existing code style
   - Includes relevant tests (when test infrastructure exists)
   - Doesn't break existing functionality

4. Push and open a pull request against `main`

5. Describe what your PR does and link any related issues

## Code Style

- Use TypeScript for all new code
- Follow Next.js App Router conventions
- Use TailwindCSS for styling (no custom CSS unless necessary)
- Keep components small and focused
- Use meaningful variable and function names

## Project Structure

```
openmicops/
├── app/              # Next.js App Router pages and layouts
├── components/       # Reusable React components
├── lib/              # Utilities, Supabase client, helpers
├── types/            # TypeScript type definitions
├── public/           # Static assets
└── supabase/         # Database migrations and seed data
```

## Areas Where Help is Needed

- **Frontend** — Host console UI, display mode, mobile responsiveness
- **Backend** — Supabase schema, realtime subscriptions, edge functions
- **Notifications** — Twilio SMS integration, Telegram bot
- **Documentation** — Setup guides, user documentation
- **Testing** — Unit tests, integration tests, E2E tests
- **Design** — UI/UX improvements, accessibility

## Questions?

Open an issue or start a discussion. We're happy to help newcomers get oriented.

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
