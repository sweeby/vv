import {
  Client,
  GatewayIntentBits,
  REST,
  Routes,
  SlashCommandBuilder,
} from 'discord.js';
import fs from 'fs';
import path from 'path';
import { randomUUID } from 'crypto';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const STORE_ADMIN_ROLE_ID = '1502448726676078704';

const config = {
  token: process.env.DISCORD_BOT_TOKEN || '',
  guildId: process.env.DISCORD_GUILD_ID || '1416816652644909109',
  storeAdminRoleId: process.env.STORE_ADMIN_ROLE_ID || STORE_ADMIN_ROLE_ID,
  apiSecret: process.env.STORE_API_SECRET || '',
  queueDir:
    process.env.STORE_QUEUE_DIR ||
    path.resolve(__dirname, '../data/discord-api'),
};

const IN_DIR = path.join(config.queueDir, 'in');
const OUT_DIR = path.join(config.queueDir, 'out');

if (!config.token) {
  console.error('DISCORD_BOT_TOKEN ontbreekt. Zet deze in je environment variables.');
  process.exit(1);
}

fs.mkdirSync(IN_DIR, { recursive: true });
fs.mkdirSync(OUT_DIR, { recursive: true });

const commands = [
  new SlashCommandBuilder()
    .setName('givecoin')
    .setDescription('Geef store coins aan een speler')
    .addStringOption((option) =>
      option.setName('speler').setDescription('Server ID, license of Discord user').setRequired(true)
    )
    .addIntegerOption((option) =>
      option.setName('aantal').setDescription('Aantal coins').setRequired(true).setMinValue(1)
    ),
  new SlashCommandBuilder()
    .setName('removecoin')
    .setDescription('Haal store coins af van een speler')
    .addStringOption((option) =>
      option.setName('speler').setDescription('Server ID, license of Discord user').setRequired(true)
    )
    .addIntegerOption((option) =>
      option.setName('aantal').setDescription('Aantal coins').setRequired(true).setMinValue(1)
    ),
  new SlashCommandBuilder()
    .setName('checkcoins')
    .setDescription('Bekijk store coins saldo van een speler')
    .addStringOption((option) =>
      option.setName('speler').setDescription('Server ID, license of Discord user').setRequired(true)
    ),
].map((command) => command.toJSON());

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function callStoreApi(body) {
  const requestId = randomUUID();
  const inFile = path.join(IN_DIR, `${requestId}.json`);
  const outFile = path.join(OUT_DIR, `${requestId}.json`);

  fs.writeFileSync(
    inFile,
    JSON.stringify({
      ...body,
      secret: config.apiSecret,
    })
  );

  for (let attempt = 0; attempt < 40; attempt += 1) {
    await sleep(500);

    if (!fs.existsSync(inFile) && !fs.existsSync(outFile)) {
      return { success: false, message: 'Request verdween uit de queue.' };
    }

    if (fs.existsSync(outFile)) {
      try {
        const response = JSON.parse(fs.readFileSync(outFile, 'utf8'));
        fs.unlinkSync(outFile);
        return response;
      } catch {
        return { success: false, message: 'Ongeldige server response.' };
      }
    }
  }

  return {
    success: false,
    message: 'Geen antwoord van FiveM server. Is tebexwrapper gestart?',
  };
}

function parseTarget(input) {
  const value = input.trim();

  if (value.startsWith('<@') && value.endsWith('>')) {
    return { discordTargetId: value.replace(/[<@!>]/g, '') };
  }

  if (/^\d{17,20}$/.test(value)) {
    return { discordTargetId: value };
  }

  return { target: value };
}

function hasStoreAdminRole(member) {
  return member?.roles?.cache?.has(config.storeAdminRoleId) === true;
}

const rest = new REST({ version: '10' }).setToken(config.token);

const client = new Client({ intents: [GatewayIntentBits.Guilds] });

client.once('ready', async () => {
  console.log(`Store bot ingelogd als ${client.user.tag}`);

  await rest.put(Routes.applicationGuildCommands(client.user.id, config.guildId), {
    body: commands,
  });

  console.log('Slash commands geregistreerd: /givecoin /removecoin /checkcoins');
  console.log(`Queue map: ${config.queueDir}`);
  console.log(`Alleen gebruikers met rol ${config.storeAdminRoleId} kunnen commands uitvoeren.`);
});

client.on('interactionCreate', async (interaction) => {
  if (!interaction.isChatInputCommand()) return;

  const member = interaction.member;
  if (!hasStoreAdminRole(member)) {
    await interaction.reply({
      content: 'Je hebt de **Store Admin** Discord rol nodig om dit te gebruiken.',
      ephemeral: true,
    });
    return;
  }

  const spelerInput = interaction.options.getString('speler', true);
  const targetPayload = parseTarget(spelerInput);
  const amount = interaction.options.getInteger('aantal', false);

  await interaction.deferReply({ ephemeral: true });

  const apiBody = {
    ...targetPayload,
    amount,
    action:
      interaction.commandName === 'givecoin'
        ? 'add'
        : interaction.commandName === 'removecoin'
          ? 'remove'
          : 'check',
    discordUser: interaction.user.tag,
    discordUserId: interaction.user.id,
  };

  const result = await callStoreApi(apiBody);

  if (!result.success) {
    await interaction.editReply(`❌ ${result.message || 'Actie mislukt'}`);
    return;
  }

  await interaction.editReply(`✅ ${result.message}`);
});

client.login(config.token);
