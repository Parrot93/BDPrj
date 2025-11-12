-- MySQL Workbench Forward Engineering

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- -----------------------------------------------------
-- Schema NuovoDb
-- -----------------------------------------------------

-- -----------------------------------------------------
-- Schema NuovoDb
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `NuovoDb` DEFAULT CHARACTER SET utf8 ;
USE `NuovoDb` ;

-- -----------------------------------------------------
-- Table `NuovoDb`.`Autobus`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Autobus` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Autobus` (
  `Matricola` INT NOT NULL,
  `Data_matricola` DATE NOT NULL,
  PRIMARY KEY (`Matricola`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`GPS`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`GPS` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`GPS` (
  `Latitudine` DOUBLE NOT NULL,
  `Longitudine` DOUBLE NOT NULL,
  `autobus_Matricola` INT NOT NULL,
  `id_partenza` VARCHAR(5) NOT NULL,
  PRIMARY KEY (`autobus_Matricola`),
  INDEX `fk_GPS_autobus_idx` (`autobus_Matricola` ASC) VISIBLE,
  CONSTRAINT `fk_GPS_autobus`
    FOREIGN KEY (`autobus_Matricola`)
    REFERENCES `NuovoDb`.`Autobus` (`Matricola`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`Tratta`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Tratta` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Tratta` (
  `id_tratta` INT NOT NULL,
  `id_fermata` INT NOT NULL,
  `Posizione` INT NOT NULL,
  `Latitudine` DOUBLE NOT NULL,
  `longitudine` DOUBLE NOT NULL,
  PRIMARY KEY (`id_tratta`, `id_fermata`),
  INDEX `posizione` (`Posizione` ASC) VISIBLE)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`Autista`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Autista` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Autista` (
  `Nome` VARCHAR(25) NOT NULL,
  `Cognome` VARCHAR(25) NOT NULL,
  `dataNascita` DATE NOT NULL,
  `Npatente` VARCHAR(15) NOT NULL,
  `ScadenzaPatente` DATE NOT NULL,
  `CodiceFiscale` VARCHAR(45) NOT NULL,
  `LuogoNascita` VARCHAR(45) NOT NULL,
  PRIMARY KEY (`CodiceFiscale`, `ScadenzaPatente`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`Partenze`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Partenze` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Partenze` (
  `idPartenza` VARCHAR(5) NOT NULL,
  `dataPartenza` DATETIME NOT NULL,
  `id_tratta` INT NOT NULL,
  PRIMARY KEY (`idPartenza`, `id_tratta`),
  INDEX `fk_Partenze_idtratta_idx` (`id_tratta` ASC) INVISIBLE,
  CONSTRAINT `fk_Partenze_idtratta`
    FOREIGN KEY (`id_tratta`)
    REFERENCES `NuovoDb`.`Tratta` (`id_tratta`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`Assegnato`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Assegnato` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Assegnato` (
  `autobus_Matricola` INT NOT NULL,
  `Autista_codiceFiscale` VARCHAR(45) NOT NULL,
  `id_partenza` VARCHAR(5) NOT NULL,
  INDEX `fk_assegnato_Autista1_idx` (`Autista_codiceFiscale` ASC) INVISIBLE,
  PRIMARY KEY (`autobus_Matricola`, `Autista_codiceFiscale`, `id_partenza`),
  INDEX `fk_partenze_idx` (`id_partenza` ASC) VISIBLE,
  CONSTRAINT `fk_autobus_has_Tratta_autobus1`
    FOREIGN KEY (`autobus_Matricola`)
    REFERENCES `NuovoDb`.`Autobus` (`Matricola`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_assegnato_Autista1`
    FOREIGN KEY (`Autista_codiceFiscale`)
    REFERENCES `NuovoDb`.`Autista` (`CodiceFiscale`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT `fk_partenze`
    FOREIGN KEY (`id_partenza`)
    REFERENCES `NuovoDb`.`Partenze` (`idPartenza`)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION)
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`Utente`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Utente` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Utente` (
  `username` VARCHAR(45) NOT NULL,
  `password` VARCHAR(32) NOT NULL,
  `ruolo` VARCHAR(8) NOT NULL,
  PRIMARY KEY (`username`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`Abbonamento`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Abbonamento` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Abbonamento` (
  `idAbbonamento` VARCHAR(5) NOT NULL,
  `dataScadenza` DATE NOT NULL,
  `dataUltimoUtilizzo` TIMESTAMP NULL,
  `valido` TINYINT(1) NOT NULL,
  PRIMARY KEY (`idAbbonamento`))
ENGINE = InnoDB;


-- -----------------------------------------------------
-- Table `NuovoDb`.`Biglietto`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`Biglietto` ;

CREATE TABLE IF NOT EXISTS `NuovoDb`.`Biglietto` (
  `idBiglietto` VARCHAR(5) NOT NULL,
  `utilizzato` TINYINT(1) NULL,
  `dataUtilizzo` TIMESTAMP NULL,
  PRIMARY KEY (`idBiglietto`))
ENGINE = InnoDB;

USE `NuovoDb` ;

-- -----------------------------------------------------
-- Placeholder table for view `NuovoDb`.`PosizioneBus`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `NuovoDb`.`PosizioneBus` (`posizione` INT, `id_fermata` INT, `id_tratta` INT, `autobus_matricola` INT);

-- -----------------------------------------------------
-- procedure assegnaAutistiBusTratte
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`assegnaAutistiBusTratte`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `assegnaAutistiBusTratte` (in matricola int, in id varchar(5), cf varchar(16))
BEGIN 
	declare exit handler for sqlexception
 begin
	rollback;
    resignal;
 end;
    set transaction isolation level repeatable read;
    start transaction;
    insert assegnato (autobus_matricola, id_partenza,autista_codicefiscale)
    values(matricola,id,cf);
    commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure sostituisciAutobus
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`sostituisciAutobus`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `sostituisciAutobus` (in var_id_partenza varchar(5), in M_da_sostituire int,out rows_affected int)
BEGIN 
	declare exit handler for sqlexception 
    begin
		rollback;
		resignal;
	end;
    set transaction isolation level repeatable read;
    set transaction read write;
    start transaction;
		UPDATE assegnato 
		SET   autobus_matricola = M_da_sostituire
		WHERE id_partenza = var_id_partenza;	
		set rows_affected=row_count();
	commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure rinnovaAbbonamento
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`rinnovaAbbonamento`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `rinnovaAbbonamento`(IN N_abbonamento VARCHAR(5),out rows_affected int)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
		RESIGNAL;
	END;
	SET TRANSACTION ISOLATION LEVEL repeatable read;
	SET TRANSACTION READ WRITE;
    START TRANSACTION;
	UPDATE abbonamento 
	SET valido = TRUE, dataScadenza = DATE_ADD(CURRENT_DATE(), INTERVAL 1 YEAR) 
	WHERE idAbbonamento = N_abbonamento;
	SET rows_affected =row_count();
    COMMIT;
    
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure convalidaAbbonamento
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`convalidaAbbonamento`;

DELIMITER $$
USE `NuovoDb`$$
create PROCEDURE `convalidaAbbonamento` (IN N_abbonamento VARCHAR(5))
BEGIN
    DECLARE EXIT handler FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    START TRANSACTION;

    select idAbbonamneto,dataUltimoUtilizzo,valido 
    from abbonamento 
    where idabbonamento = N_abbonamento;
    
        update abbonamento
        set dataUltimoUtilizzo = current_timestamp(0)
        where idabbonamento = N_abbonamento;
    
    COMMIT;
END;$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure sostituisciAutista
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`sostituisciAutista`;

DELIMITER $$
USE `NuovoDb`$$
create PROCEDURE `sostituisciAutista` (in var_id_partenza varchar(5), in CF_da_sostituire varchar(16),out affected_rows int)
BEGIN 
		DECLARE EXIT handler FOR SQLEXCEPTION 
	BEGIN 
        ROLLBACK;
        RESIGNAL;
    END;
	SET TRANSACTION ISOLATION LEVEL repeatable read;
    SET transaction read write;
	START TRANSACTION;
			update assegnato
			set autista_codiceFiscale=CF_da_sostituire
			where id_partenza=var_id_partenza;
            set affected_rows= row_count();
			commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure timbra_biglietto
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`timbra_biglietto`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `timbra_biglietto` (in Nbiglietto varchar(5))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    START TRANSACTION;
UPDATE biglietto 
SET 
    utilizzato = TRUE
WHERE
    idbiglietto = Nbiglietto;
COMMIT;
END;$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure aggiorna_posizione_autobus
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`aggiorna_posizione_autobus`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `aggiorna_posizione_autobus` (in lat double,in lon double ,id_part int)
BEGIN
update gps
set latitudine=lat, longitudine=lon
where id_partenza=id_part;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure login
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`login`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `login` (in var_username varchar(45), in var_pass varchar (45),out var_role INT)
BEGIN
	declare var_user_role ENUM('Admin','Autista');
	SELECT ruolo INTO var_user_role 
	FROM utente
	WHERE username = var_username  AND `password` = md5(var_pass) ;
	case var_user_role
		when 'Admin' then
			set var_role=1;
		when 'Autista' then
			set var_role=2;
		else 
			set var_role=3;
    end case;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure visualizza_fermate_mancanti
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`visualizza_fermate_mancanti`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `visualizza_fermate_mancanti` (in N_fermata int)
BEGIN 
	DECLARE EXIT handler FOR SQLEXCEPTION 
	BEGIN 
        ROLLBACK;
        RESIGNAL;
	END;
	SET TRANSACTION ISOLATION LEVEL READ committed;
    SET TRANSACTION READ ONLY;
	START TRANSACTION;
	SELECT 
		id_fermata, fermate_mancanti, id_tratta
	FROM
		(SELECT 
        (f.posizione - a.posizione) AS fermate_mancanti,
            f.id_fermata,a.id_tratta
			FROM
			posizionebus a
			JOIN tratta f ON f.id_tratta = a.id_tratta
			WHERE
			(f.posizione - a.posizione) > 0) AS fermate_mancanti
	WHERE
		id_fermata = N_fermata;
COMMIT;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure visualizza_assegnamenti
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`visualizza_assegnamenti`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `visualizza_assegnamenti` ()
BEGIN
	declare exit handler for sqlexception

    begin
		rollback;
        resignal;
    end;
	set transaction isolation level read uncommitted;
	set transaction read only;
	start transaction;
			select* from assegnato a
			join partenze p on a.id_partenza=p.idPartenza;
	commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure visualizza_assegnamenti_autista
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`visualizza_assegnamenti_autista`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `visualizza_assegnamenti_autista` (in var_cf_autista varchar(16))
BEGIN 
	DECLARE EXIT handler FOR SQLEXCEPTION 
	BEGIN 
        ROLLBACK;
        RESIGNAL;
    END;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    set transaction read only;
	START TRANSACTION;
	select* from assegnato a
	join partenze p on a.id_partenza=p.idPartenza
	where Autista_codiFiscale=var_cf_autista;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure visualizza_assegnameti_autobus
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`visualizza_assegnameti_autobus`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `visualizza_assegnameti_autobus` (in var_matricola_bus int)
BEGIN
	select* from assegnato a
	join partenze p on a.id_partenza=p.idPartenza
	where autobus_matricola=var_matricola_bus;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure elimina_assegnazione
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`elimina_assegnazione`;

DELIMITER $$
USE `NuovoDb`$$
create PROCEDURE `elimina_assegnazione` (in var_id_partenza varchar(5),out rows_affected int)
BEGIN
	declare exit handler for sqlexception
    begin
		rollback;
        resignal;
	end;
    set transaction isolation level repeatable read;
    set transaction read write;
    start transaction;
    
	delete from assegnato 
	where id_partenza = var_id_partenza;
	SET rows_affected=row_count();
	
    commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure visualizza_assegnamenti_da_oggi
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`visualizza_assegnamenti_da_oggi`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `visualizza_assegnamenti_da_oggi` ()
BEGIN
	declare exit handler for sqlexception

    begin
		rollback;
        resignal;
    end;
	set transaction isolation level read uncommitted;
	set transaction read only;
	start transaction;

		select * from assegnato 
		where id_partenza in
		(select idpartenza from partenze where datapartenza >= now());
commit ;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure prossimaPartenza_veicolo
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`prossimaPartenza_veicolo`;

DELIMITER $$
USE `NuovoDb`$$
create PROCEDURE `prossimaPartenza_veicolo` (in var_matricolaVeicolo int)
	BEGIN
		declare exit handler for sqlexception
		begin 
			rollback;
			resignal;
		end;
	set transaction isolation level read uncommitted;
	set transaction read only;
	start transaction;
		select datapartenza from partenze where 
		idpartenza = (SELECT id_partenza
				FROM assegnato 
				WHERE autobus_matricola = var_matricolaVeicolo)
		AND datapartenza >= CURDATE()
		ORDER BY datapartenza asc 
		limit 1;
    commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure visualizza_autisti_disponibili
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`visualizza_autisti_disponibili`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `visualizza_autisti_disponibili` (in id_partenza varchar(5))
BEGIN
DECLARE EXIT handler FOR SQLEXCEPTION 
	BEGIN 
        	ROLLBACK;
        	RESIGNAL;
	END;
	SET TRANSACTION ISOLATION LEVEL READ committed;
    	SET TRANSACTION READ ONLY;
	START TRANSACTION;

SELECT a.codiceFiscale,nome,cognome
FROM Autista a
WHERE a.CodiceFiscale NOT IN (
    SELECT asg.Autista_codiceFiscale
    FROM Assegnato asg
    JOIN Partenze p ON asg.id_partenza = p.idPartenza
    WHERE p.dataPartenza = (
        SELECT dataPartenza
        FROM Partenze
        WHERE idPartenza = id_Partenza
    )
);
Commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- procedure visualizza_bus_disponibili
-- -----------------------------------------------------

USE `NuovoDb`;
DROP procedure IF EXISTS `NuovoDb`.`visualizza_bus_disponibili`;

DELIMITER $$
USE `NuovoDb`$$
CREATE PROCEDURE `visualizza_bus_disponibili` (in id_partenza varchar(5))
BEGIN
DECLARE EXIT handler FOR SQLEXCEPTION 
	BEGIN 
        	ROLLBACK;
        	RESIGNAL;
	END;
	SET TRANSACTION ISOLATION LEVEL READ committed;
	SET TRANSACTION READ ONLY;
	START TRANSACTION;
	SELECT Matricola
	FROM Autobus a
	WHERE a.Matricola NOT IN (
		SELECT asg.autobus_Matricola
		FROM Assegnato asg
		JOIN Partenze p ON asg.id_partenza = p.idPartenza
		WHERE p.dataPartenza = (
			SELECT dataPartenza
			FROM Partenze
			WHERE idPartenza = id_Partenza)
	);
Commit;
END$$

DELIMITER ;

-- -----------------------------------------------------
-- View `NuovoDb`.`PosizioneBus`
-- -----------------------------------------------------
DROP TABLE IF EXISTS `NuovoDb`.`PosizioneBus`;
DROP VIEW IF EXISTS `NuovoDb`.`PosizioneBus` ;
USE `NuovoDb`;
CREATE  OR REPLACE VIEW `PosizioneBus` AS
-- mi permette di valutare in quale posizione dell'itinerario si trova l'autobus
SELECT t.posizione,t.id_fermata,t.id_tratta,g.autobus_matricola
FROM GPS g
JOIN partenze p ON g.id_partenza = p.idPartenza 
JOIN Tratta t ON p.id_tratta = t.id_tratta
WHERE g.Latitudine = t.Latitudine AND g.Longitudine = t.Longitudine;
USE `NuovoDb`;

DELIMITER $$

USE `NuovoDb`$$
DROP TRIGGER IF EXISTS `NuovoDb`.`GPS_BEFORE_UPDATE` $$
USE `NuovoDb`$$
CREATE DEFINER = CURRENT_USER TRIGGER `NuovoDb`.`GPS_BEFORE_UPDATE` BEFORE UPDATE ON `GPS` FOR EACH ROW
BEGIN
declare var_id_tratta int ;
SELECT  id_tratta INTO var_id_tratta FROM
    partenze where idPartenza=new.id_partenza;
if not exists(
	select 1
	from tratta where id_tratta=var_id_tratta and latitudine=new.latitudine and longitudine=new.longitudine
	)then 
    SIGNAL SQLSTATE '45006' SET MESSAGE_TEXT = 'le coordinate non corrispondono';
end if;
END$$


USE `NuovoDb`$$
DROP TRIGGER IF EXISTS `NuovoDb`.`Assegnato_BEFORE_INSERT_AUTISTA` $$
USE `NuovoDb`$$
CREATE DEFINER = CURRENT_USER TRIGGER `NuovoDb`.`Assegnato_BEFORE_INSERT_AUTISTA` BEFORE INSERT ON `Assegnato` FOR EACH ROW
BEGIN
	declare var_dataPartenza datetime;
	SELECT dataPartenza
INTO var_dataPartenza FROM
    Partenze
WHERE
    idPartenza = NEW.id_Partenza;
IF var_dataPartenza in(
	select dataPartenza 
	from assegnato a
	join partenze p on p.idPartenza=a.id_Partenza
	where autista_codicefiscale=new.autista_codicefiscale) then

	signal sqlstate '45001'	set message_text= 'l autista è già occupato nell orario scelto';
end if;
END;$$


USE `NuovoDb`$$
DROP TRIGGER IF EXISTS `NuovoDb`.`Assegnato_BEFORE_INSERT_BUS` $$
USE `NuovoDb`$$
CREATE DEFINER = CURRENT_USER TRIGGER `NuovoDb`.`Assegnato_BEFORE_INSERT_BUS` BEFORE INSERT ON `Assegnato` FOR EACH ROW
BEGIN
declare var_dataPartenza datetime;
SELECT 
    dataPartenza
INTO var_dataPartenza FROM
    Partenze
WHERE
    idPartenza = NEW.id_Partenza;
IF var_dataPartenza in(
	select dataPartenza 
	from assegnato a
	join partenze p on p.idPartenza=a.id_Partenza
	where autobus_matricola=new.autobus_matricola) then

	signal sqlstate '45002'	set message_text= 'l autobus è già occupato nell orario scelto';
end if;
END$$


USE `NuovoDb`$$
DROP TRIGGER IF EXISTS `NuovoDb`.`Assegnato_BEFORE_UPDATE_AUTISTA` $$
USE `NuovoDb`$$
CREATE DEFINER = CURRENT_USER TRIGGER `NuovoDb`.`Assegnato_BEFORE_UPDATE_AUTISTA` BEFORE UPDATE ON `Assegnato` FOR EACH ROW
BEGIN
	declare var_dataPartenza datetime;
	SELECT 
		dataPartenza
	INTO var_dataPartenza FROM Partenze
	WHERE idPartenza = new.id_Partenza;
	IF var_dataPartenza in(
						select dataPartenza 
						from assegnato a
						join partenze p on p.idPartenza=a.id_Partenza
						where autista_codicefiscale=NEW.autista_codicefiscale
						and a.id_Partenza!=NEW.id_Partenza)
                        then
						signal sqlstate '45003'	set message_text= 'l autista è già occupato nell orario scelto';
	end if;
END;$$


USE `NuovoDb`$$
DROP TRIGGER IF EXISTS `NuovoDb`.`Assegnato_BEFORE_UPDATE_BUS` $$
USE `NuovoDb`$$
CREATE DEFINER = CURRENT_USER TRIGGER `NuovoDb`.`Assegnato_BEFORE_UPDATE_BUS` BEFORE UPDATE ON `Assegnato` FOR EACH ROW
BEGIN
	declare var_dataPartenza datetime;
	SELECT 
		dataPartenza
	INTO var_dataPartenza FROM Partenze
	WHERE idPartenza = new.id_Partenza;
	IF var_dataPartenza in(
						select dataPartenza 
						from assegnato a
						join partenze p on p.idPartenza=a.id_Partenza
						where autobus_Matricola=NEW.autobus_Matricola
						and a.id_Partenza!=NEW.id_Partenza)
                        then
						signal sqlstate '45004'	set message_text= 'l autobus già occupato';
	end if;
END;$$


USE `NuovoDb`$$
DROP TRIGGER IF EXISTS `NuovoDb`.`Abbonamento_BEFORE_UPDATE` $$
USE `NuovoDb`$$
$$


USE `NuovoDb`$$
DROP TRIGGER IF EXISTS `NuovoDb`.`Biglietto_BEFORE_UPDATE` $$
USE `NuovoDb`$$
CREATE DEFINER = CURRENT_USER TRIGGER `NuovoDb`.`Biglietto_BEFORE_UPDATE` BEFORE UPDATE ON `Biglietto` FOR EACH ROW
BEGIN
	declare var_valido bool;
    declare var_dataUtilizzo date;
	SELECT 
    utilizzato
INTO var_valido FROM
    biglietto
WHERE
    idbiglietto = new.idbiglietto;
	
IF var_valido = true then
signal sqlstate '45005' set message_text='biglietto già timbrato';
ELSE 

SET new.utilizzato = true;
set new.datautilizzo=current_timestamp();
END IF;
END$$


DELIMITER ;
SET SQL_MODE = '';
DROP USER IF EXISTS Admin;
SET SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
CREATE USER 'Admin' IDENTIFIED BY 'Admin';

GRANT EXECUTE ON procedure `NuovoDb`.`visualizza_assegnamenti_autista` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`rinnovaAbbonamento` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`visualizza_assegnameti_autobus` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`visualizza_assegnamenti_da_oggi` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`sostituisciAutista` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`assegnaAutistiBusTratte` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`sostituisciAutobus` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`elimina_assegnazione` TO 'Admin';
GRANT EXECUTE ON procedure `NuovoDb`.`visualizza_assegnamenti` TO 'Admin';
SET SQL_MODE = '';
DROP USER IF EXISTS Utente;
SET SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
CREATE USER 'Utente' IDENTIFIED BY 'Utente';

GRANT EXECUTE ON procedure `NuovoDb`.`visualizza_fermate_mancanti` TO 'Utente';
SET SQL_MODE = '';
DROP USER IF EXISTS Conducente;
SET SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
CREATE USER 'Conducente' IDENTIFIED BY 'Conducente';

SET SQL_MODE = '';
DROP USER IF EXISTS login;
SET SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';
CREATE USER 'login' IDENTIFIED BY 'login';

GRANT EXECUTE ON procedure `NuovoDb`.`login` TO 'login';

SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
-- begin attached script 'script1'
-- utenti
insert into utente (username,password,ruolo) values ("Daniele",md5('Daniele'),'Autista');
insert into utente (username,password,ruolo) values ("Marco",md5('Marco'),'Admin');

-- autisti
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Harmony','McCullough','1993-08-20','6UVYuxqRLpHXtO6','2026-09-21','CXEVXIYWVARUA2YU','Port Hertafort');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Edwina','Bosco','2017-10-10','i756Qpb3qNe3W99','2017-05-11','4KUL53TB2DD2KVXW','North Arjun');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Emilio','Effertz','2021-12-15','Lb1Gn53MbciT2t3','2015-09-05','H4HO5L36OELQXXWQ','Larissaview');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Sally','Waters','2022-12-26','TSXkN6bb7rJf5l5','2029-07-08','T5QL39YJBD0JDRNP','West Chandler');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Rodger','Blanda','2012-05-16','lzb4n7JwybQZ9d9','2011-07-20','257U3TZ7W8R0SU80','Melynashire');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'May','Rice','2009-11-07','ry5hG0Bf0FbqU6l','1993-01-23','16QW3FFCO2W50RX2','New Meaganview');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Katlyn','Gibson','2017-01-16','3cejQ4wE6zkb117','2019-08-31','7GEJ9U1R5XB7C81A','Marshallport');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Evan','Kihn','2016-05-02','RY7H9Ae0N90Q1B0','2022-03-21','ZS97QY29YISV8QTY','East Melissachester');
INSERT INTO `NuovoDb`.`Autista` (`Nome`, `Cognome`, `dataNascita`, `Npatente`, `ScadenzaPatente`, `CodiceFiscale`, `LuogoNascita`)values( 'Evelyn','Balistreri','2024-02-20','DAEdfH0CJD370fy','2015-04-08','6BH23EKMIDXNAVME','Nolanside');


-- autobus 
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '1476','2012-07-17');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '1504','2007-09-10');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '2030','2009-10-22');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '5567','2003-03-30');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '5280','2006-01-30');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '9373','1997-07-13');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '5126','2023-09-11');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '6755','1994-06-22');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '5212','1993-04-26');
INSERT INTO `nuovodb`.`autobus` (`Matricola`, `Data_matricola`)values( '5724','2025-07-12');


-- tratte
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','44221','0','4569','2877');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','62691','1','2551','2847');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','23911','2','1883','7582');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','25271','3','630','3350');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','27801','4','2756','2032');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','88221','5','1029','1560');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','76581','6','3814','8501');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','15241','7','7434','3094');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','70321','8','6206','2404');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '363','71311','9','2319','1166');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','27321','0','475','2486');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','70031','1','5315','3554');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','39881','2','8360','6604');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','78551','3','6581','7460');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','37971','4','1276','6973');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','30191','5','8401','7989');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','42251','6','2648','462');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','85411','7','9594','8769');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','31551','8','1711','3180');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '232','43911','9','1364','800');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','24701','0','8093','4587');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','84651','1','5546','5266');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','56511','2','5893','8003');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','43251','3','903','9149');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','37101','4','810','995');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','14621','5','5463','4637');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','13791','6','4517','4499');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','89501','7','8106','2610');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','16141','8','538','517');
INSERT INTO `nuovodb`.`tratta` (`Id_tratta`, `id_fermata`,`posizione`,`latitudine`,`longitudine`)values( '223','40441','9','847','1276');


-- partenze 

INSERT INTO `nuovodb`.`partenze` (`idPartenza`, `datapartenza`,`id_tratta`)values( '63820','2025-03-29','363');
INSERT INTO `nuovodb`.`partenze` (`idPartenza`, `datapartenza`,`id_tratta`)values( 'OFP8M','2023-06-27','363');
INSERT INTO `nuovodb`.`partenze` (`idPartenza`, `datapartenza`,`id_tratta`)values( '63ZXA','2003-01-17','363');
INSERT INTO `nuovodb`.`partenze` (`idPartenza`, `datapartenza`,`id_tratta`)values( 'C44SX','2022-03-01','232');
INSERT INTO `nuovodb`.`partenze` (`idPartenza`, `datapartenza`,`id_tratta`)values( 'CZYOK','2008-07-23','232');
INSERT INTO `nuovodb`.`partenze` (`idPartenza`, `datapartenza`,`id_tratta`)values( 'VSEG6','2029-11-13','363');
INSERT INTO `nuovodb`.`partenze` (`idPartenza`, `datapartenza`,`id_tratta`)values( 'X7FRY','2005-02-12','232');


-- assegnamenti
call nuovodb.assegnaAutistiBusTratte(1476, '63820', 'CXEVXIYWVARUA2YU');
call nuovodb.assegnaAutistiBusTratte(1504, 'OFP8M', '4KUL53TB2DD2KVXW');
call nuovodb.assegnaAutistiBusTratte(2030, 'C44SX', 'H4HO5L36OELQXXWQ');


-- abbonamenti
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'C13MX','1999-10-12','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'Y43W9','2019-08-02','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'U8LAN','2011-06-01','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '0OWOR','2006-04-19','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '1QGP8','2026-10-23','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '82D7E','2019-02-01','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'AM5H4','1999-12-03','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '95QMO','2017-01-14','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '196UL','1999-04-04','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '04ZPK','2004-03-20','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '6OWMU','2018-08-13','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'WOY5E','1995-09-20','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '92S8J','2019-01-08','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '1AMRZ','2003-03-27','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '60YKZ','2009-12-06','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'RGCYB','1997-09-11','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'ZHSQ2','2012-10-09','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'S6TBP','1990-05-19','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'PV247','2012-02-13','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'H9MP9','2016-05-15','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '738FC','1992-01-23','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'ULZ9B','1994-12-09','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'XOUP8','2016-12-26','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'Y9EJM','2014-06-20','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'LMOQS','2020-04-10','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '4DY0X','2020-01-17','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '7U1ZG','2009-04-28','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'TKJAL','2015-01-26','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'MTAP0','1999-09-13','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '684XE','2008-07-15','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '31465','2025-12-07','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'Z0EEV','2021-03-29','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'C78K7','2006-10-19','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'DD2XS','2009-09-06','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'E1OOP','2011-11-24','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'VHMOZ','1999-08-14','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'ZR2B5','1993-07-09','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'ZT004','2013-09-19','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'VRJHT','1996-05-22','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'O3QG6','2016-04-05','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'ZJQ6E','2016-12-26','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '7R62X','2018-08-28','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '5EYH7','1993-06-19','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'NF2DI','2006-09-27','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'S3PYF','2003-03-20','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'TZ8WT','1998-07-20','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '6L4E4','1995-10-05','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( 'FH5TG','1993-02-12','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '0NZTQ','2002-07-18','0');
INSERT INTO `nuovodb`.`abbonamento` (`idAbbonamento`, `dataScadenza`,`valido`)values( '9OURH','1992-02-25','0');

INSERT INTO `nuovodb`.`gps` (`Latitudine`, `Longitudine`,`autobus_matricola`,`id_partenza`)values( '4569','2877','1476','63820');

-- end attached script 'script1'
