# 1. Check for syntax errors in httpd.conf
# sudo /usr/local/apache2/bin/apachectl -t

# 2. Start the Apache server daemon
# sudo /usr/local/apache2/bin/apachectl -k start

for i in {1..100}; do
	echo "$i"
	/usr/local/apache2/bin/ab -n 500 -c 10 http://127.0.0.1/1kb.bin >> /home/gao/code-pac-linux-credential/evaluation/usenix27/httpd_500_1.txt
	/usr/local/apache2/bin/ab -n 500 -c 10 http://127.0.0.1/10kb.bin >> /home/gao/code-pac-linux-credential/evaluation/usenix27/httpd_500_10.txt
	/usr/local/apache2/bin/ab -n 500 -c 10 http://127.0.0.1/1000kb.bin >> /home/gao/code-pac-linux-credential/evaluation/usenix27/httpd_500_1000.txt
	/usr/local/apache2/bin/ab -n 1000 -c 10 http://127.0.0.1/1kb.bin >> /home/gao/code-pac-linux-credential/evaluation/usenix27/httpd_1000_1.txt
	/usr/local/apache2/bin/ab -n 1000 -c 10 http://127.0.0.1/10kb.bin >> /home/gao/code-pac-linux-credential/evaluation/usenix27/httpd_1000_10.txt
	/usr/local/apache2/bin/ab -n 1000 -c 10 http://127.0.0.1/1000kb.bin >> /home/gao/code-pac-linux-credential/evaluation/usenix27/httpd_1000_1000.txt
done
