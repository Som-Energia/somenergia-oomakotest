<%
from mako.template import Template

def render(text_to_render, object_):
    return Template(text_to_render).render_unicode(object=object_, format_exceptions=True)

t_obj = object.pool.get('poweremail.templates')
md_obj = object.pool.get('ir.model.data')
template_header_id = md_obj.get_object_reference(object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_header')[1]
template_footer_id = md_obj.get_object_reference(object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_footer')[1]
plantilla_header = render(t_obj.read(object._cr, object._uid, [template_header_id], ['def_body_text'])[0]['def_body_text'], object)
plantilla_footer = render(t_obj.read(object._cr, object._uid, [template_footer_id], ['def_body_text'])[0]['def_body_text'], object)
end_date = object.end_date
formatted_date = end_date[8:10] + '/' + end_date[5:7] + '/' + end_date[0:4]
%>
<div>${plantilla_header}</div>
<table class="email-wrapper" role="presentation" width="100%" cellspacing="0" cellpadding="0">
<tbody><tr><td align="center">
<table class="email-content" role="presentation" width="100%" cellspacing="0" cellpadding="0">
<tbody><tr><td class="email-masthead">
<table class="header" role="presentation" width="570" cellspacing="0" cellpadding="0" align="center">
<tbody><tr>
<th align="right"><span style="font-weight: 400;"><img style="height: 85px;" src="https://i1.wp.com/blog.somenergia.coop/wp-content/uploads/2014/08/gravatar.png" alt="SOM Energia"></span></th>
<th class="sublogo sublogo-bold" align="left"><span style="font-weight: 400;">GURB</span></th>
</tr></tbody></table>
</td></tr>
<tr><td class="email-body" width="570">
<table class="email-body_inner" role="presentation" width="570" cellspacing="0" cellpadding="0" align="center">
<tbody><tr><td class="content-cell">
<p class="f-fallback" style="line-height: 1.5;"><br>Hola, ${object.partner_id.name},</p>
% if object.partner_id.lang == 'ca_ES':
<p class="f-fallback" style="line-height: 1.5;">T’informem que la baixa del servei GURB s’ha fet efectiva a data ${formatted_date}.</p>
<p>Fins llavors has estat rebent l’energia que et pertocava segons la teva participació, a la següent factura es cobrarà la part proporcional a la quota mensual del servei.</p>
<p>Si tens qualsevol dubte ens pots escriure a l’adreça <a href="mailto:gurb@somenergia.coop">gurb@somenergia.coop</a>.</p>
<p>Moltes gràcies per la teva participació.</p>
<p>Salutacions,</p>
<p>Equip de Som Energia</p>
% else:
<p class="f-fallback" style="line-height: 1.5;">Te informamos que la baja del servicio GURB se ha hecho efectiva a fecha ${formatted_date}.</p>
<p>Hasta entonces has estado recibiendo la energía que te correspondía según tu participación, en la siguiente factura se cobrará la parte proporcional a la cuota mensual del servicio.</p>
<p>Si tienes cualquier duda puedes escribirnos a la dirección <a href="mailto:gurb@somenergia.coop">gurb@somenergia.coop</a>.</p>
<p>Muchas gracias por tu participación.</p>
<p>Saludos,</p>
<p>Equipo de Som Energia</p>
% endif
<p><a href="http://www.somenergia.coop"><span style="color: #000000;">www.somenergia.coop</span></a></p>
</td></tr></tbody></table>
</td></tr></tbody></table>
</td></tr></tbody></table>
<div>${plantilla_footer}</div>
