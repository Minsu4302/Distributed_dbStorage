VERSION=4.95.2
curl -fOL https://github.com/coder/code-server/releases/download/v$VERSION/code-server_${VERSION}_amd64.deb
sudo dpkg -i code-server_${VERSION}_amd64.deb
ls
rm code-server_4.95.2_amd64.deb 
sudo vi /usr/local/bin/vscode-passwd
sudo chmod +x /usr/local/bin/vscode-passwd
sudo vi /etc/systemd/system/code-server.service
sudo systemctl enable code-server.service
sudo systemctl restart code-server.service
