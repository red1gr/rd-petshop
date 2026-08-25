# RD-PETSHOP SCRIPT

[![GitHub issues](https://img.shields.io/github/issues/red1gr/rd-petshop?style=for-the-badge&logo=github&logoColor=white)](https://github.com/red1gr/rd-petshop/issues)
[![GitHub license](https://img.shields.io/github/license/red1gr/rd-petshop?style=for-the-badge&logo=apache&logoColor=white)](LICENSE)

## OVERVIEW

Rd-petshop is a comprehensive pet ownership system designed for QBCore-based FiveM servers. It provides a complete workflow for players to visit a physical pet shop, purchase various animal companions, and manage their pets through a dedicated interface, including the ability to summon pets to follow them in the game world.

## FEATURES

- **Physical Pet Shop:** A dedicated shop location featuring a shopkeeper NPC and a variety of animal models on display for players to browse.
- **Animal Purchasing:** An integrated buying system that allows players to purchase dogs, cats, and rabbits using their bank balance.
- **Pet Management Menu:** A dedicated `/pet` command that opens a UI for managing ownership and pet details.
- **Companion Summoning:** The ability to "wake up" a pet, causing the animal to spawn and follow the player.
- **Custom Naming:** A renaming system that allows players to give their pets a unique name, limited to 8 characters.
- **Pet Resale:** A selling mechanism that allows players to sell their current pet back for half of its original purchase price.
- **Database Persistence:** Full integration with MySQL to ensure pet ownership and names are saved to the player's profile.

## TECH STACK

[![Lua](https://img.shields.io/badge/Lua-5.4-2C2D72.svg?style=for-the-badge&logo=lua&logoColor=white)](https://www.lua.org/)
[![JavaScript](https://img.shields.io/badge/JavaScript-ES6-F7DF1E.svg?style=for-the-badge&logo=javascript&logoColor=black)](https://developer.mozilla.org/en-US/docs/Web/JavaScript)
[![HTML5](https://img.shields.io/badge/HTML5-Latest-E34F26.svg?style=for-the-badge&logo=html5&logoColor=white)](https://developer.mozilla.org/en-US/docs/Web/HTML)
[![CSS3](https://img.shields.io/badge/CSS3-Latest-1572B6.svg?style=for-the-badge&logo=css3&logoColor=white)](https://developer.mozilla.org/en-US/docs/Web/CSS)
[![MySQL](https://img.shields.io/badge/MySQL-Latest-4479A1.svg?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)

### INSTALLATION

1. **Database Setup**
    - Execute the provided SQL file to add the necessary `dog` and `dogname` columns to your `players` table.
    ```sql
    -- Run the contents of rdPetShop/sql.sql
    ```

2. **Resource Deployment**
    - Move the `rdPetShop` and `rdPetmanager` folders into your server's resources directory.
    ```text
    resources/
    └── [scripts]/
        ├── rdPetShop/
        └── rdPetmanager/
    ```

3. **Server Configuration**
    - Add the following lines to your `server.cfg` to ensure the resources start in the correct order.
    ```cfg
    ensure rdPetShop
    ensure rdPetmanager
    ```

4. **Dependency Verification**
    - Ensure your server has `qb-core` and `mysql-async` installed and running, as these are required for data handling and framework integration.

## PROJECT STRUCTURE

```text
rd-petshop/
├── rdPetShop/               # Pet shop purchasing and selling logic
│   ├── client.lua           # Shop spawning, NPC handling, and UI triggers
│   ├── server.lua           # Purchase/sale transactions and DB updates
│   ├── fxmanifest.lua       # Resource manifest
│   ├── sql.sql              # Database schema updates
│   └── html/                # Shop interface (HTML/CSS/JS)
└── rdPetmanager/            # Pet ownership and companion management
    ├── client.lua           # Companion summoning and menu logic
    ├── server.lua           # Pet data retrieval and renaming logic
    ├── fxmanifest.lua       # Resource manifest
    └── html/                # Management interface (HTML/CSS/JS)
```

## CONTRIBUTING

- WE WELCOME CONTRIBUTIONS! IF YOU HAVE SUGGESTIONS FOR IMPROVEMENTS, FEATURE REQUESTS, OR BUG REPORTS, PLEASE OPEN AN ISSUE OR SUBMIT A PULL REQUEST ON OUR GITHUB REPOSITORY.

## LICENSE

- THIS PROJECT IS LICENSED UNDER THE [APACHE-2.0](LICENSE) - SEE THE [LICENSE](LICENSE) FILE FOR DETAILS.

## SUPPORT & CONTACT

- ISSUES: [GITHUB ISSUES](https://github.com/red1gr/rd-petshop/issues)
- CONTACT: [SUPPORT CONTACT](mailto:mail@red1gr.dev)
