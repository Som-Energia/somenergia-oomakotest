<%
from mako.template import Template

def render(text_to_render, object_):
    return Template(text_to_render).render_unicode(object=object_, format_exceptions=True)

t_obj = object.pool.get('poweremail.templates')
md_obj = object.pool.get('ir.model.data')
template_header_id = md_obj.get_object_reference(object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_header_v2')[1]
template_footer_id = md_obj.get_object_reference(object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_footer_v2')[1]
plantilla_header = render(t_obj.read(object._cr, object._uid, [template_header_id], ['def_body_text'])[0]['def_body_text'], object)
plantilla_footer = render(t_obj.read(object._cr, object._uid, [template_footer_id], ['def_body_text'])[0]['def_body_text'], object)
%>
${plantilla_header}
% if object.partner_id.lang != "es_ES":
<br/>
Hola,<br/>
<br/>
T’informem que el descompte social ja ha estat activat correctament.<br/>
A partir d’aquest moment, ja el veuràs aplicat segons les condicions establertes. Si tens qualsevol dubte o necessites més informació, no dubtis a contactar amb nosaltres.<br/>
Seguim en contacte.<br/>
Salutacions,<br/>
% endif
% if object.partner_id.lang != "ca_ES" and object.partner_id.lang != "es_ES":
<br/><hr/><br/>
% endif
% if object.partner_id.lang != "ca_ES":
<br/>
Hola,<br/>
<br/>
Te informamos que el descuento social ya ha sido activado correctamente.<br/>
A partir de ese momento, ya lo verás aplicado según las condiciones establecidas. Si tienes cualquier duda o necesitas más información, no dudes en contactar con nosotros.<br/>
Seguimos en contacto.<br/>
Saludos,<br/>
% endif
<br/>
${plantilla_footer}
