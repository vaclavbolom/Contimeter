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