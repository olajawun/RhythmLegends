# Rhythm Legends 

## 🎼 Overview

Rhythm Legends is an innovative blockchain-based rhythm game where musicians compete in epic beat battles. Built on the Stacks blockchain, players submit their rhythmic interpretations of musical challenges and earn STX royalties for perfect performances.

## 🎮 How to Play

### The Performance Cycle

1. **Track Production**: A producer creates a new beat track with a hidden perfect rhythm
2. **Performance Phase**: Musicians join and submit their rhythm interpretations
3. **Track Ending**: Recording session closes when the time limit expires
4. **Scoring**: Performances are scored against the perfect rhythm
5. **Royalty Distribution**: Perfect performers claim their STX rewards

## 🌟 Key Features

- **Decentralized Music Studio**: Fully on-chain beat battle system
- **Performer Records**: Comprehensive tracking of your musical journey
- **Royalty Pool**: Automated reward distribution for top performers
- **Combo System**: Build impressive streaks of perfect performances
- **Studio Management**: Maestro controls for special situations

## 🏗️ Technical Architecture

### State Management
- `next-track-id`: Sequential track identifier
- `studio-entry-fee`: Required STX to produce or perform (default: 1 STX)
- `studio-funds`: Total STX held by the studio contract

### Data Storage
- **beat-tracks**: Complete track information and metadata
- **performer-rhythms**: Individual performance submissions
- **track-champions**: Perfect performers per track
- **performer-records**: Lifetime statistics for each musician

## 🎹 Core Functions

### For Producers
```clarity
(produce-track 
  (melody-description (string-ascii 200)) 
  (perfect-rhythm (string-ascii 100)) 
  (recording-blocks uint))
```
Create a new beat challenge with your secret perfect rhythm.

### For Performers
```clarity
(perform-track 
  (track-id uint) 
  (submitted-rhythm (string-ascii 100)))
```
Submit your rhythmic interpretation to compete for royalties.

```clarity
(claim-royalties (track-id uint))
```
Collect your earned royalties after a perfect performance.

### Track Management
```clarity
(end-track (track-id uint))
(mix-track (track-id uint))
(score-performance (track-id uint) (performer principal))
```

## 🔐 Security Features

- Principal-based authentication system
- Block height validated recording windows
- Duplicate performance prevention
- Royalty claim verification
- Maestro emergency override capabilities

## 💎 Economics

- **Entry Fee**: 1 STX (configurable by Maestro)
- **Royalty Split**: 50% of total pool distributed among perfect performers
- **Studio Reserve**: Remaining funds for platform operations

## 🚀 Getting Started

### Requirements
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for entry fees
- Clarity development tools (for deployment)

### Deploy Contract
```bash
clarinet contract deploy rhythm-legends
```

### Example Usage
```clarity
;; Produce your first track
(contract-call? .rhythm-legends produce-track 
  "Epic dubstep drop with heavy bass" 
  "BOOM-TICK-BOOM-BOOM-TICK" 
  u1500)

;; Perform on a track
(contract-call? .rhythm-legends perform-track 
  u1 
  "BOOM-TICK-BOOM-BOOM-TICK")
```

## 📊 Performer Statistics

Track your musical career:
- **Tracks Entered**: Total performances submitted
- **Perfect Scores**: Successfully matched rhythms
- **Total Royalties**: Lifetime STX earnings
- **Combo Streak**: Current consecutive perfect performances
- **Max Combo**: Best streak achieved

## 🔍 Read-Only Queries

Access data without gas costs:
- `get-beat-track`: Full track details
- `get-track-summary`: Public track information
- `get-performer-rhythm`: Check your submission
- `get-performer-record`: View your statistics
- `is-track-recording`: Check if track accepts performances
- `can-claim-royalties`: Verify reward eligibility

## 🎯 Strategy Guide

1. **Listen Carefully**: Study the melody description for rhythm clues
2. **Time Management**: Submit before the recording-end block
3. **Build Combos**: Perfect performances create valuable streaks
4. **Mix Strategy**: Balance quantity vs quality of performances

## ⚠️ Error Codes

| Code | Description |
|------|-------------|
| u100 | Maestro-only function access |
| u101 | Track not found in studio |
| u102 | Already performed on this track |
| u103 | Track recording has ended |
| u104 | Insufficient tokens for entry |
| u105 | Track not ended yet |
| u400-u407 | Validation errors |

## 🏆 Leaderboard

Performers ranked by:
- Total perfect scores achieved
- Current combo streak length
- Total royalties earned
- Performance success rate
- Maximum combo record

## 🎨 Rhythm Notation

Popular rhythm patterns:
- **BOOM-TICK**: Basic 4/4 beat
- **SNAP-CLAP-SNAP**: Syncopated rhythm
- **KICK-HAT-SNARE-HAT**: Drum pattern
- **BASS-DROP-BASS**: EDM style
- **ONE-TWO-THREE-FOUR**: Counting rhythm

## 🛠️ Development

### Testing
```bash
clarinet test
clarinet check
```

### Integration Example
```typescript
import { RhythmLegendsContract } from './contracts';

const track = await contract.produceTrack({
  melody: "Smooth jazz with piano",
  rhythm: "JAZZ-SWING-JAZZ",
  duration: 2000
});
```

## 📝 License

MIT License - Create your own rhythm games!

## 🤝 Community

### Contributing
1. Fork the repository
2. Create a feature branch
3. Test thoroughly with Clarinet
4. Submit detailed pull request

### Support
- **GitHub Issues**: Bug reports and features
- **Discord**: Join the rhythm community
- **Docs**: Complete API reference

## 🗺️ Roadmap

### Current (v1.0)
- ✅ Core beat battle mechanics
- ✅ Royalty distribution system
- ✅ Performance tracking

### Upcoming (v1.5)
- 🔲 Multi-track competitions
- 🔲 Musician guilds
- 🔲 Rare beat NFTs
- 🔲 Live performance mode

### Future (v2.0)
- 🔲 Cross-chain music platform
- 🔲 Advanced rhythm patterns
- 🔲 Collaborative tracks
- 🔲 Music marketplace

## 🎤 Featured Producers

Top producers create the most challenging tracks. Become a legend!

## 🎧 Sound Design

While the contract handles rhythm matching, integrate with:
- Web Audio API for sound playback
- Tone.js for music generation
- MIDI controllers for input
- Real-time visualization libraries

## 📱 Mobile Support

Optimized for mobile rhythm gaming experiences with responsive touch controls.

## 🌐 Social Links

- **Website**: [Coming Soon]
- **Twitter**: [@RhythmLegends]
- **Discord**: [Join Server]
- **YouTube**: [Watch Battles]

---
