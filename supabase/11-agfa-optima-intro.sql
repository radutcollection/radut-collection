-- Agfa Optima 500 Sensor: shorter intro
update public.docs
set data = data
  || jsonb_build_object('introEn', 'A 35mm viewfinder camera with automatic exposure, made by Agfa in Munich from 1969 to 1974. It was the first camera with Agfa''s orange Sensor shutter release.')
  || jsonb_build_object('introRo', 'Un aparat cu vizor pe film de 35mm, cu expunere automată, fabricat de Agfa la München între 1969 și 1974. A fost primul aparat cu butonul portocaliu de declanșare Sensor.')
where path = 'cameras/cagfaoptima500sensor';
