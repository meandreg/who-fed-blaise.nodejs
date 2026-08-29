ALTER USER 'root'@'%' IDENTIFIED VIA unix_socket ; 
ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket ; 
--DROP USER 'root'@'localhost' ;

SELECT host,user,plugin FROM mysql.user;