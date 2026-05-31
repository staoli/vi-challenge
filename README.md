# vi-challenge
Challenge to imporve vi skilss
sudo gcc submit_result.c -o /usr/local/bin/submit_result
sudo chown root:root /usr/local/bin/submit_result
sudo chmod 4755 /usr/local/bin/submit_result

# Ensure logs exist and are root-only
sudo touch /var/log/vi_challenge/results.log /var/log/vi_challenge/details.log
sudo chmod 600 /var/log/vi_challenge/*.log


# Encrypt and decrypt a file
openssl enc -aes-256-cbc -salt -pbkdf2 -iter 100000 -pass pass:mypass  -in myfile  -out enc_file
openssl enc -d -aes-256-cbc -pbkdf2 -iter 100000 -pass pass:mypasx -in dec_file

# sudoers
ost ALL=(ALL) NOPASSWD: /home/ost/submit_result

