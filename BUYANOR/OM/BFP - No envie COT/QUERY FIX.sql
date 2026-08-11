

UPDATE (
select segment1, description, ATTRIBUTE13
from mtl_system_items
where organization_id = (select organization_id from mtl_parameters where organization_code = 'BFP')
and ATTRIBUTE13 is not null
--order by 1
) set attribute13 = null

