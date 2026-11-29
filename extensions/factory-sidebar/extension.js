const vscode = require('vscode');

function activate(context) {
  const launch = new vscode.TreeItem('Open Factory Droid');
  launch.iconPath = new vscode.ThemeIcon('hubot');
  launch.command = {
    command: 'factory-vscode-extension.openFactory',
    title: 'Open Factory Droid'
  };
  context.subscriptions.push(vscode.window.registerTreeDataProvider(
    'factory-launcher.start',
    {
      getTreeItem: item => item,
      getChildren: () => [launch]
    }
  ));
}

module.exports = { activate };
