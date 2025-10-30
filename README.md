# 🎬 Dynamic Collectible Film Posters

An evolving NFT collection where film poster collectibles transform based on real-world movie milestones! 🌟

## 🎯 Overview

Dynamic Collectible Film Posters is a Clarity smart contract that creates NFTs representing movie posters that evolve through three distinct stages as films achieve various milestones:

- **Stage 0** 🖤: Black & White Poster (Initial mint)
- **Stage 1** 🎨: Full Color Poster (Film reaches success milestones)  
- **Stage 2** ✨: Animated Poster (Film achieves legendary status)

## 🚀 Features

### 🎪 Core Functionality
- **Film Registration**: Create new films with metadata
- **Poster Minting**: Mint collectible posters for registered films
- **Evolution System**: Automatic poster upgrades based on film milestones
- **Marketplace**: Built-in trading system for posters
- **Batch Operations**: Evolve multiple posters simultaneously

### 📊 Evolution Criteria

#### Stage 1 (B&W → Color) 🎨
- Box office: $1,000,000+
- Critics score: 70%+
- Time milestone: 1008 blocks (~1 week)

#### Stage 2 (Color → Animated) ✨  
- Awards count: 3+
- Audience score: 85%+
- Time milestone: 4320 blocks (~1 month)

## 🛠 Usage Instructions

### 📝 Owner Functions

#### Create a Film
```clarity
(create-film "Inception" "Christopher Nolan")
```

#### Mint Posters
```clarity
(mint-poster u1 "Inception Poster" "https://poster-uri.com" 'SP1234...)
```

#### Update Film Stats
```clarity
(update-film-stats u1 u5000000 u2 u85 u92)
```

### 👤 User Functions

#### Evolve Your Poster
```clarity
(evolve-poster u1)
```

#### List for Sale
```clarity
(list-poster u1 u1000000)
```

#### Buy a Poster
```clarity
(buy-poster u1)
```

### 🔍 Read-Only Functions

#### Check Evolution Status
```clarity
(can-evolve u1)
(get-token-evolution-stage u1)
```

#### Get Film Info
```clarity
(get-film u1)
(get-token-metadata u1)
```

## 📚 Contract Structure

### 🗄 Data Maps
- `films`: Film metadata and milestone requirements
- `token-metadata`: NFT details and evolution stages  
- `marketplace`: Active listings for trading
- `token-evolution-stage`: Current evolution level per token

### ⚡ Key Functions

| Function | Description | Access |
|----------|-------------|---------|
| `create-film` | Register new film | Owner Only |
| `mint-poster` | Create new poster NFT | Owner Only |
| `evolve-poster` | Upgrade poster stage | Owner/Token Owner |
| `update-film-stats` | Update milestone data | Owner Only |
| `list-poster` | Create marketplace listing | Token Owner |
| `buy-poster` | Purchase listed poster | Anyone |

## 🎮 Testing

Run contract validation:
```bash
clarinet check
```

Run full test suite:
```bash
clarinet test
```

## 🏗 Deployment

Deploy to testnet:
```bash
clarinet deploy --testnet
```

Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## 🔧 Configuration

The contract uses these default milestone timing:
- **Release Milestone**: 144 blocks (~1 day)
- **Success Milestone**: 1008 blocks (~1 week)  
- **Legendary Milestone**: 4320 blocks (~1 month)

## 💎 Evolution Examples

1. **Film Release** 🎬: Posters start as black & white
2. **Box Office Success** 💰: Posters gain full color after $1M+ revenue
3. **Critical Acclaim** 🏆: Posters become animated after 3+ awards

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Make your changes  
4. Run tests with `clarinet test`
5. Submit pull request

## 📄 License

MIT License - see LICENSE file for details

---

*Built with ❤️ using Clarinet and Stacks blockchain*
