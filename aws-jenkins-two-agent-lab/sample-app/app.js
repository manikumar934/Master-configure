const fs = require('node:fs');
const path = require('node:path');

function health() {
  return { status: 'ok', service: 'jenkins-two-agent-sample' };
}

function build() {
  const out = path.join(__dirname, 'dist');
  fs.mkdirSync(out, { recursive: true });
  fs.copyFileSync(__filename, path.join(out, 'app.js'));
  fs.copyFileSync(path.join(__dirname, 'package.json'), path.join(out, 'package.json'));
  console.log(`Build output created at ${out}`);
}

if (require.main === module) {
  if (process.argv.includes('--build')) build();
  else if (process.argv.includes('--health-check')) {
    const result = health();
    console.log(JSON.stringify(result));
    if (result.status !== 'ok') process.exitCode = 1;
  } else {
    console.log('Sample application. Use --build or --health-check.');
  }
}

module.exports = { health };
