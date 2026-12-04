
-- SELECT * FROM pg_available_extensions;
CREATE EXTENSION IF NOT EXISTS timescaledb CASCADE;
CREATE EXTENSION IF NOT EXISTS PostGIS CASCADE;
CREATE EXTENSION IF NOT EXISTS tablefunc CASCADE;

--ALTER EXTENSION timescaledb UPDATE;
--ALTER EXTENSION tablefunc UPDATE;
--ALTER EXTENSION postgis UPDATE;
-- ALTER EXTENSION timescaledb UPDATE;

-- DROP SCHEMA ml;
CREATE SCHEMA ml;
-- DROP SCHEMA water;

/*
drop table ml.thingConfiguration;
drop table ml.thing;

drop table ml.model;
drop table ml.properties;
*/ 



CREATE TYPE ml.PropertyTypes AS ENUM ('configuration', 'runtime', 'constraint');
--CREATE TYPE ml.CustomProperty AS (cpName text, cpValue text);

create table ml.model(
	modelId				int primary key,
	modelName			text,
	modelDescription	text,
	runtimeTable		text			
);

create table ml.thing(
	thingId				text ,
	thingName			text ,
	modelId				int  REFERENCES ml.model (modelId),
	location			geography,
	PRIMARY key (thingId)
);


CREATE INDEX thing_location_idx
  ON ml.thing
  USING GIST (location);

create table ml.calculation(
	calculationId	text,
	calculationName	text,
	modelId			int REFERENCES ml.model(modelId),
	PRIMARY key (calculationId)
);

create table ml.properties(
	propertyId				int primary key,
	modelId					int  REFERENCES ml.model (modelId),
	propertyName			text,	
	propertyValues			jsonb
);

create table ml.thingConfiguration(
	propertyId				int REFERENCES ml.properties(propertyId),
	thingId					text REFERENCES ml.thing (thingId),
	propertyConfig			jsonb,
	primary key(propertyId, thingId)
);


-- Drop table

-- DROP TABLE ml.thingruntime;

CREATE TABLE ml.runtime (
	created timestamptz NOT NULL,
	thingid varchar(30) NULL,
	vals jsonb NULL,
	CONSTRAINT runtime_thingid_fkey FOREIGN KEY (thingid) REFERENCES ml.thing(thingid),
	PRIMARY KEY (thingid, created)
);
create unique index UQ_runtime on ml.runtime(thingid, created DESC);
SELECT create_hypertable('ml.runtime', 'created', chunk_time_interval => interval '1 day');


-- Drop table
-- DROP TABLE ml."structure";

CREATE TABLE ml."structure" (
	structureid serial NOT NULL,
	structurename text NULL,
	parentid int4 NULL,
	properties jsonb NULL,
	location geography NULL,
	CONSTRAINT structure_pkey PRIMARY KEY (structureid),
	CONSTRAINT structure_parentid_fkey FOREIGN KEY (parentid) REFERENCES ml.structure(structureid)
);

CREATE TABLE ml."thingstructure" (
	id serial NOT NULL,
	structureid int NOT null references ml."structure"(structureid),
	thingid varchar(60) NOT null references ml."thing"(thingid),
	CONSTRAINT thingstructure_pkey PRIMARY KEY (id)
);
create unique index UQ_thingstructure on ml.thingstructure(thingId, structureid);

-- Generic KPI, not necessarily adhered to Thing
-- KPI is virtual thing
-- DROP TABLE ml.kpiruntime;
create table ml.calculationruntime(
	calculationId text not null,
	thingId text not null , -- KPI is virtual thing, definition there
	created timestamptz NOT NULL,
	vals jsonb NULL,
	unique (thingid, created, vals),
	PRIMARY KEY (calculationId, thingId, created)
);
SELECT create_hypertable('ml.calculationruntime', 'created', chunk_time_interval => interval '1 day');
create unique index UQ_KPIRUNTIME on ml.calculationruntime(calculationId,thingId, created DESC);
--drop table ml.kpiruntime;

-- create database sequence
CREATE SEQUENCE ml.thingserial START 1;
CREATE SEQUENCE ml.signalid MAXVALUE 3999 START 3001;

insert into ml.model values(1,'unknown');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(2, 'signal', 'Description of signals', 'ml.properties');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(3, 'pyrolysis', 'Pyrolisis runtime data', 'ml.runtime');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(4, 'pyrolysismetadata', 'Pyrolisis metadata', 'ml.properties');


do
$$
DECLARE modelId int = 4;
BEGIN
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4001, 'AcquisitionStart', '{"description": "Time stamp of data acquisition start."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4002, 'AcquisitionEnd', '{"description": "Time stamp of data acquisition end."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4003, 'MeasurementStart', '{"description": "Time stamp of experiment start."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4004, 'MeasurementEnd', '{"description": "Time stamp of experiment end."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4005, 'Measurement Description', '{"description": "Metadata related to measurement."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4006, 'Customer', '{"description": "Metadata related to measurement."}');
END
$$;

-- SELECT * FROM pg_available_extensions;
CREATE EXTENSION IF NOT EXISTS timescaledb CASCADE;
CREATE EXTENSION IF NOT EXISTS PostGIS CASCADE;
CREATE EXTENSION IF NOT EXISTS tablefunc CASCADE;

--ALTER EXTENSION timescaledb UPDATE;
--ALTER EXTENSION tablefunc UPDATE;
--ALTER EXTENSION postgis UPDATE;
-- ALTER EXTENSION timescaledb UPDATE;

-- DROP SCHEMA ml;
CREATE SCHEMA ml;
-- DROP SCHEMA water;

/*
drop table ml.thingConfiguration;
drop table ml.thing;

drop table ml.model;
drop table ml.properties;
*/ 



CREATE TYPE ml.PropertyTypes AS ENUM ('configuration', 'runtime', 'constraint');
--CREATE TYPE ml.CustomProperty AS (cpName text, cpValue text);

create table ml.model(
	modelId				int primary key,
	modelName			text,
	modelDescription	text,
	runtimeTable		text			
);

create table ml.thing(
	thingId				text ,
	thingName			text ,
	modelId				int  REFERENCES ml.model (modelId),
	location			geography,
	PRIMARY key (thingId)
);


CREATE INDEX thing_location_idx
  ON ml.thing
  USING GIST (location);

create table ml.calculation(
	calculationId	text,
	calculationName	text,
	modelId			int REFERENCES ml.model(modelId),
	PRIMARY key (calculationId)
);

create table ml.properties(
	propertyId				int primary key,
	modelId					int  REFERENCES ml.model (modelId),
	propertyName			text,	
	propertyValues			jsonb
);

create table ml.thingConfiguration(
	propertyId				int REFERENCES ml.properties(propertyId),
	thingId					text REFERENCES ml.thing (thingId),
	propertyConfig			jsonb,
	primary key(propertyId, thingId)
);


-- Drop table

-- DROP TABLE ml.thingruntime;

CREATE TABLE ml.runtime (
	created timestamptz NOT NULL,
	thingid varchar(30) NULL,
	vals jsonb NULL,
	CONSTRAINT runtime_thingid_fkey FOREIGN KEY (thingid) REFERENCES ml.thing(thingid),
	PRIMARY KEY (thingid, created)
);
create unique index UQ_runtime on ml.runtime(thingid, created DESC);
SELECT create_hypertable('ml.runtime', 'created', chunk_time_interval => interval '1 day');


-- Drop table
-- DROP TABLE ml."structure";

CREATE TABLE ml."structure" (
	structureid serial NOT NULL,
	structurename text NULL,
	parentid int4 NULL,
	properties jsonb NULL,
	location geography NULL,
	CONSTRAINT structure_pkey PRIMARY KEY (structureid),
	CONSTRAINT structure_parentid_fkey FOREIGN KEY (parentid) REFERENCES ml.structure(structureid)
);

CREATE TABLE ml."thingstructure" (
	id serial NOT NULL,
	structureid int NOT null references ml."structure"(structureid),
	thingid varchar(60) NOT null references ml."thing"(thingid),
	CONSTRAINT thingstructure_pkey PRIMARY KEY (id)
);
create unique index UQ_thingstructure on ml.thingstructure(thingId, structureid);

-- Generic KPI, not necessarily adhered to Thing
-- KPI is virtual thing
-- DROP TABLE ml.kpiruntime;
create table ml.calculationruntime(
	calculationId text not null,
	thingId text not null , -- KPI is virtual thing, definition there
	created timestamptz NOT NULL,
	vals jsonb NULL,
	unique (thingid, created, vals),
	PRIMARY KEY (calculationId, thingId, created)
);
SELECT create_hypertable('ml.calculationruntime', 'created', chunk_time_interval => interval '1 day');
create unique index UQ_KPIRUNTIME on ml.calculationruntime(calculationId,thingId, created DESC);
--drop table ml.kpiruntime;

-- create database sequence
CREATE SEQUENCE ml.thingserial START 1;
CREATE SEQUENCE ml.signalid MAXVALUE 2999 START 2001;

insert into ml.model values(1,'unknown');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(2, 'signal', 'Description of signals', 'ml.properties');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(3, 'pyrolysis', 'Pyrolisis runtime data', 'ml.runtime');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(4, 'pyrolysismetadata', 'Pyrolisis metadata', 'ml.properties');


do
$$
DECLARE modelId int = 4;
BEGIN
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4001, 'AcquisitionStart', '{"description": "Time stamp of data acquisition start."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4002, 'AcquisitionEnd', '{"description": "Time stamp of data acquisition end."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4003, 'MeasurementStart', '{"description": "Time stamp of experiment start."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4004, 'MeasurementEnd', '{"description": "Time stamp of experiment end."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4005, 'Measurement Description', '{"description": "Metadata related to measurement."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4006, 'Customer', '{"description": "Metadata related to measurement."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4007, 'MaterialAmount', '{"description": "Weight of material inserted into pyrolysis unit."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4008, 'Fuel', '{"description": "Fuel for pyrolysis."}');
END
$$;

-- SELECT * FROM pg_available_extensions;
CREATE EXTENSION IF NOT EXISTS timescaledb CASCADE;
CREATE EXTENSION IF NOT EXISTS PostGIS CASCADE;
CREATE EXTENSION IF NOT EXISTS tablefunc CASCADE;

--ALTER EXTENSION timescaledb UPDATE;
--ALTER EXTENSION tablefunc UPDATE;
--ALTER EXTENSION postgis UPDATE;
-- ALTER EXTENSION timescaledb UPDATE;

-- DROP SCHEMA ml;
CREATE SCHEMA ml;
-- DROP SCHEMA water;

/*
drop table ml.thingConfiguration;
drop table ml.thing;

drop table ml.model;
drop table ml.properties;
*/ 



CREATE TYPE ml.PropertyTypes AS ENUM ('configuration', 'runtime', 'constraint');
--CREATE TYPE ml.CustomProperty AS (cpName text, cpValue text);

create table ml.model(
	modelId				int primary key,
	modelName			text,
	modelDescription	text,
	runtimeTable		text			
);

create table ml.thing(
	thingId				text ,
	thingName			text ,
	modelId				int  REFERENCES ml.model (modelId),
	location			geography,
	PRIMARY key (thingId)
);


CREATE INDEX thing_location_idx
  ON ml.thing
  USING GIST (location);

create table ml.calculation(
	calculationId	text,
	calculationName	text,
	modelId			int REFERENCES ml.model(modelId),
	PRIMARY key (calculationId)
);

create table ml.properties(
	propertyId				int primary key,
	modelId					int  REFERENCES ml.model (modelId),
	propertyName			text,	
	propertyValues			jsonb
);

create table ml.thingConfiguration(
	propertyId				int REFERENCES ml.properties(propertyId),
	thingId					text REFERENCES ml.thing (thingId),
	propertyConfig			jsonb,
	primary key(propertyId, thingId)
);


-- Drop table

-- DROP TABLE ml.thingruntime;

CREATE TABLE ml.runtime (
	created timestamptz NOT NULL,
	thingid varchar(30) NULL,
	vals jsonb NULL,
	CONSTRAINT runtime_thingid_fkey FOREIGN KEY (thingid) REFERENCES ml.thing(thingid),
	PRIMARY KEY (thingid, created)
);
create unique index UQ_runtime on ml.runtime(thingid, created DESC);
SELECT create_hypertable('ml.runtime', 'created', chunk_time_interval => interval '1 day');


-- Drop table
-- DROP TABLE ml."structure";

CREATE TABLE ml."structure" (
	structureid serial NOT NULL,
	structurename text NULL,
	parentid int4 NULL,
	properties jsonb NULL,
	location geography NULL,
	CONSTRAINT structure_pkey PRIMARY KEY (structureid),
	CONSTRAINT structure_parentid_fkey FOREIGN KEY (parentid) REFERENCES ml.structure(structureid)
);

CREATE TABLE ml."thingstructure" (
	id serial NOT NULL,
	structureid int NOT null references ml."structure"(structureid),
	thingid varchar(60) NOT null references ml."thing"(thingid),
	CONSTRAINT thingstructure_pkey PRIMARY KEY (id)
);
create unique index UQ_thingstructure on ml.thingstructure(thingId, structureid);

-- Generic KPI, not necessarily adhered to Thing
-- KPI is virtual thing
-- DROP TABLE ml.kpiruntime;
create table ml.calculationruntime(
	calculationId text not null,
	thingId text not null , -- KPI is virtual thing, definition there
	created timestamptz NOT NULL,
	vals jsonb NULL,
	unique (thingid, created, vals),
	PRIMARY KEY (calculationId, thingId, created)
);
SELECT create_hypertable('ml.calculationruntime', 'created', chunk_time_interval => interval '1 day');
create unique index UQ_KPIRUNTIME on ml.calculationruntime(calculationId,thingId, created DESC);
--drop table ml.kpiruntime;

-- create database sequence
CREATE SEQUENCE ml.thingserial START 1;
CREATE SEQUENCE ml.signalid MAXVALUE 2999 START 2001;

insert into ml.model values(1,'unknown');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(2, 'signal', 'Description of signals', 'ml.properties');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(3, 'pyrolysis', 'Pyrolisis runtime data', 'ml.runtime');
insert into ml.model(modelId, modelName, modelDescription, runtimeTable) values(4, 'pyrolysismetadata', 'Pyrolisis metadata', 'ml.properties');


do
$$
DECLARE modelId int = 4;
BEGIN
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4001, 'AcquisitionStart', '{"description": "Time stamp of data acquisition start."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4002, 'AcquisitionEnd', '{"description": "Time stamp of data acquisition end."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4003, 'MeasurementStart', '{"description": "Time stamp of experiment start."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4004, 'MeasurementEnd', '{"description": "Time stamp of experiment end."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4005, 'Measurement Description', '{"description": "Metadata related to measurement."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4006, 'Customer', '{"description": "Metadata related to measurement."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4007, 'MaterialAmount', '{"description": "Weight of material inserted into pyrolysis unit."}');
INSERT INTO ml.properties(modelId, propertyId, propertyName, propertyValues) VALUES(modelId, 4008, 'Fuel', '{"description": "Fuel for pyrolysis."}');
END
$$;
