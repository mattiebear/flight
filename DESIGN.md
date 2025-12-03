# Pin Flights - Design Document

## Overview

Pin Flights is a flight deal discovery application that proactively alerts users when cheap flights become available to their desired destinations. Instead of manually searching for flights, users drop pins on a map for places they want to visit, and the system monitors prices and notifies them when deals appear.

**Core Value Proposition:** Shift from manual flight searching to automated deal discovery.

## Design Aesthetic

**Theme:** Vintage adventure travel with Indiana Jones influences
- Passport stamps and travel document motifs
- Aged paper textures and vintage cartography elements
- Warm, earthy color palette (browns, tans, deep reds)
- Explorer/adventurer aesthetic without being overly nostalgic

**Visual Elements:**
- Map pins that look like vintage travel markers
- Deal notifications styled as passport stamps
- Typography inspired by old travel documents
- Subtle weathered/distressed textures

## MVP Feature Set

### In Scope
- User sets home city (hardcoded to Minneapolis initially)
- Interactive map interface to drop pins on destination cities
- Background system scans for flights within next 12 months
- Alerts when flights are below a threshold (starting with fixed $400, configurable later)
- Email notifications for new deals
- Simple list/card view of current deals

### Deferred Features
- Date range preferences per destination
- Sophisticated historical price analysis
- Multi-city trips or complex routing
- User authentication (single user initially)
- Mobile apps
- Social features or sharing
- Price tracking graphs/visualizations

## User Experience Flow

### 1. Initial Setup
1. User lands on main page showing world map centered on Minneapolis
2. Brief explainer: "Drop pins where you want to go. We'll find the deals."
3. Simple onboarding: confirm home city, set email for notifications

### 2. Adding Destinations
1. User clicks anywhere on the map
2. System resolves nearby major airports
3. Pin appears with city name
4. Pin is added to "Watching" list in sidebar
5. Background job begins monitoring that destination

### 3. Discovering Deals
1. System finds a cheap flight
2. Deal appears as a "stamp" notification in the app
3. Email sent with flight details and booking link
4. Deal shown in sidebar with:
   - Destination city
   - Price (highlighted if especially good)
   - Date range
   - Quick "Book" link
   - Option to dismiss/archive

### 4. Managing Destinations
- Sidebar shows all pinned destinations
- Can remove pins (removes monitoring)
- Visual indicator of when each destination was last checked
- Simple status: "Checking..." or "Last checked 4 hours ago"

## Key User Interfaces

### Main Map View
**Layout:**
- Full-screen map
- Sidebar (collapsible) on left showing:
  - Active pins/destinations
  - Current deals (passport stamp style)
  - Settings link
- Floating "Help" button with quick instructions

**Map Interactions:**
- Click to add pin
- Click existing pin to see details or remove
- Pins show destination name on hover
- Visual distinction between:
  - Destinations with active deals (highlighted)
  - Destinations being monitored (normal)

### Deal Card/Stamp
**Information Displayed:**
- Destination city name
- Price in large text
- Travel dates
- Airline(s)
- Number of stops
- "Book Now" button
- Small "x" to dismiss

**Styling:**
- Designed to look like a passport stamp
- Slightly rotated/irregular placement
- Border that looks stamped/inked
- Date stamp aesthetic

### Settings (Minimal)
- Email address
- Home city
- Price threshold
- Notification preferences

## Map Technology

**Library:** Leaflet.js with OpenStreetMap tiles
- Free, no API keys needed
- Clean integration with Phoenix LiveView
- Click events return lat/lng coordinates
- Customizable pin markers for vintage aesthetic

**Pin Resolution:**
When user drops a pin:
1. Capture lat/lng from click event
2. Query airports database for major airports within ~100km
3. Store airport codes for flight API queries
4. Display city name (from airport data) on pin

## Notification Strategy

### Email Notifications
**When to send:**
- New deal found below threshold
- Deal hasn't been sent for this route recently (prevent spam)

**Email Content:**
- Subject: "✈️ Cheap flight to [City]: $[Price]"
- Styled like a vintage telegram/travel document
- Key details: price, dates, airline, stops
- Clear "Book This Flight" CTA
- Link back to app to see more details
- Unsubscribe option

**Frequency Protection:**
- Don't send more than one email per destination per week
- Batch multiple deals if checking finds several at once
- Allow users to adjust notification frequency

## Mobile Considerations (Future)

While MVP is desktop-focused, design should be mobile-aware:
- Map should work on touch devices
- Responsive sidebar that works on smaller screens
- Consider PWA approach before native apps

## Success Metrics (Post-MVP)

- Number of destinations being monitored
- Deals found per week
- Email open rates
- Booking click-through rate
- User returns to app to add more destinations

## Technical Constraints

- Keep it simple enough for one developer to build and maintain
- Focus on reliability over features
- Optimize for low API costs
- Design for eventual multi-user support but don't build it yet