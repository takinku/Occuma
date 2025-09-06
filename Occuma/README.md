# Occuma Smart Contract

A magical smart contract on the Stacks blockchain that allows users to inscribe, manage, and cast spells in a decentralized academy setting.

## 🧙‍♂️ Overview

The Occuma is a smart contract that gamifies blockchain interactions through a magical theme. Users can create spells (with incantations and ritual notes), set activation conditions, and earn STX rewards when others cast their spells.

## ✨ Key Features

- **Spell Inscription**: Create spells with custom incantations, ritual notes, and activation conditions
- **Delayed Activation**: Spells can only be cast after a specified block height
- **Mana Economics**: Spell creators set a mana cost that gets transferred to them when the spell is cast
- **Spell Management**: Enchanters can revise or banish their unconsummed spells
- **Academy Controls**: The archmage can seal/unseal the academy to pause operations
- **Activity Tracking**: Chronicle system tracks each mage's activity

## 📋 Contract Structure

### Constants
- `archmage`: The contract deployer with administrative privileges
- Error codes for various failure conditions (300-307, 777)

### Data Variables
- `grimoire-index`: Counter for spell IDs
- `academy-sealed`: Boolean flag to pause/resume operations

### Data Maps
- `spell-book`: Stores all spell data indexed by spell ID
- `mage-chronicles`: Tracks activity count per user

## 🔮 Public Functions

### Spell Creation & Management

#### `inscribe-spell`
```clarity
(inscribe-spell (incantation (string-ascii 100)) (ritual-notes (string-ascii 500)) (activation-block uint) (mana-cost uint))
```
Creates a new spell in the grimoire.

**Parameters:**
- `incantation`: The spell's incantation (max 100 characters)
- `ritual-notes`: Additional spell details (max 500 characters)
- `activation-block`: Block height when spell becomes castable
- `mana-cost`: STX amount transferred to enchanter when spell is cast

**Requirements:**
- Academy must not be sealed
- Activation block must be in the future
- Mana cost must be greater than 0

#### `cast-spell`
```clarity
(cast-spell (spell-id uint))
```
Casts an active spell and transfers the mana cost to the enchanter.

**Parameters:**
- `spell-id`: The ID of the spell to cast

**Requirements:**
- Academy must not be sealed
- Spell must exist and not be consumed
- Current block height must meet or exceed activation block
- Caster must have sufficient STX for mana cost

#### `revise-spell`
```clarity
(revise-spell (spell-id uint) (new-incantation (string-ascii 100)) (new-notes (string-ascii 500)))
```
Allows spell enchanter to modify their unconsumed spell.

**Parameters:**
- `spell-id`: The ID of the spell to revise
- `new-incantation`: Updated incantation text
- `new-notes`: Updated ritual notes

**Requirements:**
- Must be called by the spell's enchanter
- Spell must not be consumed
- Academy must not be sealed

#### `banish-spell`
```clarity
(banish-spell (spell-id uint))
```
Permanently removes a spell from the grimoire.

**Parameters:**
- `spell-id`: The ID of the spell to banish

**Requirements:**
- Must be called by the spell's enchanter
- Spell must not be consumed
- Academy must not be sealed

### Administrative Functions

#### `seal-academy` / `unseal-academy`
```clarity
(seal-academy)
(unseal-academy)
```
Archmage-only functions to pause or resume academy operations.

**Requirements:**
- Must be called by the archmage (contract deployer)

## 👁️ Read-Only Functions

### `get-spell-details`
Returns complete information about a spell including enchanter, incantation, notes, activation block, mana cost, consumption status, and caster.

### `get-grimoire-index`
Returns the current spell ID counter.

### `get-mage-chronicles`
Returns the activity count for a specific mage.

### `is-academy-sealed`
Returns whether the academy is currently sealed.

### `is-spell-ready`
Checks if a spell is ready to be cast (exists, not consumed, activation block reached).

### `get-archmage`
Returns the archmage's principal address.

### `is-user-enchanter`
Checks if a specific user is the enchanter of a given spell.

## 💰 Economic Model

1. **Spell Creation**: Free to inscribe spells (only gas costs)
2. **Mana System**: Enchanters set a mana cost in STX
3. **Casting Rewards**: When someone casts a spell, the mana cost transfers from caster to enchanter
4. **Delayed Activation**: Creates anticipation and prevents immediate exploitation

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX for transaction fees and mana costs
- Access to Stacks testnet or mainnet

### Basic Usage Flow

1. **Connect your wallet** to a Stacks-compatible dApp interface
2. **Inscribe a spell** with your desired parameters
3. **Wait for activation block** to be reached
4. **Cast spells** created by others to earn their rewards
5. **Manage your spells** by revising or banishing them if needed

### Example Spell Inscription
```clarity
;; Inscribe a healing spell that activates in 100 blocks with 1000 microSTX mana cost
(contract-call? .spellcasting-academy inscribe-spell 
  "Healus Maximus" 
  "A powerful healing spell that restores vitality to the caster" 
  (+ stacks-block-height u100) 
  u1000)
```

## 🛡️ Security Features

- **Access Control**: Functions restricted to appropriate users (enchanter vs archmage)
- **State Validation**: Comprehensive checks prevent invalid operations
- **Consumption Tracking**: Spells can only be cast once
- **Emergency Controls**: Archmage can seal academy if needed

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 300 | `err-archmage-only` | Function restricted to archmage |
| 301 | `err-spell-lost` | Spell ID does not exist |
| 302 | `err-forbidden` | Insufficient permissions |
| 303 | `err-spell-duplicated` | Spell already exists |
| 304 | `err-spell-consumed` | Spell already cast |
| 305 | `err-invalid-incantation-time` | Activation block in the past |
| 306 | `err-spell-dormant` | Spell not yet ready to cast |
| 307 | (unnamed) | Invalid mana cost |
| 777 | (unnamed) | Academy is sealed |

## 🎮 Use Cases

- **Educational Games**: Learn blockchain concepts through magical interactions
- **NFT Mechanics**: Create spell-based NFT systems
- **Community Building**: Foster engagement through collaborative spellcasting
- **DeFi Gamification**: Add gaming elements to financial protocols
- **Social Experiments**: Study delayed gratification and incentive mechanisms

## 🔧 Development

### Testing
- Deploy to Stacks testnet for testing
- Use Clarinet for local development and testing
- Test edge cases like sealed academy and expired spells

### Integration
- Build frontend interfaces for spell management
- Create APIs for spell discovery and casting
- Implement notification systems for spell activation