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
clear
sudo systemctl status apache2
clear
sudo systemctl status nginx
clear
curl localhost
clear
exit
clear
sudo systemctl status apache2
sudo systemctl status nginx
curl localhost
clear
sudo apt update
clear
sudo apt install mysql-server -y
clear
sudo systemctl enable mysql --now
mysql --version
clear
sudo vim /etc/mysql/mysql.conf.d/mysqld.cnf
clear
cat /etc/mysql/mysql.conf.d/mysqld.cnf
clear
sudo systemctl restart mysql
clear
sudo mysql
clear
sudo mysql
clear
sudo mysql
clear
sudo vim /etc/mysql/mysql.conf.d/mysqld.cnf
clear
sudo vim /etc/mysql/mysql.conf.d/mysqld.cnf
clear
jobs
fg
clear
sudo systemctl restart mysql
sudo mysql -e "SHOW MASTER STATUS\G"
sudo mysql
clear
sudo systemctl stop mysql
scp -P 22 -r ubuntu@10.0.1.104:~/ "C:\32217755_distributed\mysql"
exit
