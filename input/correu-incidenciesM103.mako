<%!
    from mako.template import Template

    MOTIUS = {
        '01': u'Cliente ausente. Cliente ausente sin cita. Se deja aviso',
        '08': u'Cita concertada. Se ha demorado la actuación de acuerdo con la petición del cliente',
        '09': u'Deficiencia subsanable en la instalación. Se detecta deficiencia en la instalación y el cliente se compromete a subsanarla',
        '10': u'Deficiencia subsanable en EdM. Se detecta deficiencia en el equipo de medida y el cliente se compromete a subsanarla',
        '11': u'Trabajos pendientes de finalizar. Instalación pendiente de finalizar. El cliente se compromete a finalizar los trabajos.',
    }

    def render(text_to_render, object_):
        return Template(text_to_render).render_unicode(object=object_)
%>
<%
    polissa = object.cups_polissa_id
    es_catala = polissa.titular.lang == 'ca_ES'
    sw_obj = object.pool.get('giscedata.switching')
    pas = sw_obj.get_pas(object._cr, object._uid, object)
    if object.proces_id.name != 'M1' or not pas or pas._nom_pas != '03':
        raise ValueError('Aquesta plantilla requereix un cas M1 en el pas 03')

    incidencies = sorted(pas.incidencia_ids, key=lambda incidencia: incidencia.seq_incidencia)
    if not incidencies or any(incidencia.motiu_incidencia not in MOTIUS for incidencia in incidencies):
        raise ValueError('Cal revisar manualment els M1-03 sense motius o amb motius no coberts')
    motius = []
    for incidencia in incidencies:
        text = MOTIUS[incidencia.motiu_incidencia]
        if text not in motius:
            motius.append(text)

    p_obj = object.pool.get('res.partner')
    nom_titular = ' {}'.format(p_obj.separa_cognoms(
        object._cr, object._uid, polissa.titular.name
    )['nom']) if not object.vat_enterprise() else ''

    t_obj = object.pool.get('poweremail.templates')
    md_obj = object.pool.get('ir.model.data')
    header_id = md_obj.get_object_reference(
        object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_header_v2'
    )[1]
    footer_id = md_obj.get_object_reference(
        object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_footer_v2'
    )[1]
    plantilla_header = render(t_obj.read(
        object._cr, object._uid, [header_id], ['def_body_text']
    )[0]['def_body_text'], object)
    plantilla_footer = render(t_obj.read(
        object._cr, object._uid, [footer_id], ['def_body_text']
    )[0]['def_body_text'], object)
%>
${plantilla_header}
<table width="100%" frame="below">
    <tr>
        <td>
            <span style="font-size: small;"><strong>${u'Contracte' if es_catala else u'Contrato'} Som Energia nº ${polissa.name | h}</strong></span>
        </td>
    </tr>
    <tr>
        <td>
            <span style="font-size: xx-small;">${u'Adreça punt de subministrament' if es_catala else u'Dirección del punto de suministro'}: ${object.cups_id.direccio | h}</span>
        </td>
    </tr>
    <tr>
        <td>
            <span style="font-size: xx-small;">${u'Codi CUPS' if es_catala else u'Código CUPS'}: ${object.cups_id.name | h}</span>
        </td>
    </tr>
    <tr>
        <td>
            <span style="font-size: xx-small;">Titular: ${polissa.titular.name | h}</span>
        </td>
    </tr>
</table>
% if es_catala:
    ${correu_cat()}
% else:
    ${correu_es()}
% endif
${plantilla_footer}

<%def name="llistat_motius()">
    % for motiu in motius:
        <p><strong>“${motiu | h}”</strong></p>
    % endfor
</%def>

<%def name="correu_cat()">
    <p>Hola${nom_titular | h},</p>
    <p>
        Referent a la teva sol·licitud, l'empresa de distribució elèctrica ens ha notificat que no podrà fer efectiva la gestió en el termini esperat i que el procés es pot allargar fins a trenta dies naturals.
    </p>
    <p>
        ${u'El motiu d’aquesta demora segons la distribuïdora és:' if len(motius) == 1 else u'Els motius d’aquesta demora segons la distribuïdora són:'}
    </p>
    ${llistat_motius()}
    <p>
        L'empresa distribuïdora ha contactat amb tu per explicar-te si cal alguna gestió per la teva part? Si no has rebut cap comunicació, pots intentar trucar a la distribuïdora de la teva zona per obtenir més informació. Tingues en compte que sovint no és necessària cap gestió per part teva i només cal esperar que l'empresa subcontractada de la teva zona finalitzi el tràmit.
    </p>
    <p>
        T'informarem per correu electrònic de qualsevol nova comunicació per part de la distribuïdora.
    </p>
    <p>Quedem a la teva disposició per qualsevol dubte o consulta.</p>
    Salutacions,<br>
    <br>
    Equip de Som Energia<br>
    <a href="mailto:modifica@somenergia.coop">modifica@somenergia.coop</a><br>
    <a href="https://www.somenergia.coop/ca/">www.somenergia.coop</a>
</%def>

<%def name="correu_es()">
    <p>Hola${nom_titular | h},</p>
    <p>
        Referente a tu solicitud, la empresa de distribución eléctrica nos ha notificado que no podrá hacer efectiva la gestión en el plazo esperado y que el trámite se puede alargar hasta treinta días naturales.
    </p>
    <p>
        ${u'El motivo de esta demora según la distribuidora es:' if len(motius) == 1 else u'Los motivos de esta demora según la distribuidora son:'}
    </p>
    ${llistat_motius()}
    <p>
        ¿La empresa distribuidora te ha contactado para explicar si es necesaria alguna gestión por tu parte? Si no has recibido ninguna comunicación, puedes intentar contactar con la distribuidora de tu zona para obtener más información. Ten en cuenta que a menudo no es necesario hacer ninguna gestión y solo hay que esperar a que la empresa subcontratada pueda finalizar el trabajo.
    </p>
    <p>
        Te iremos informando por correo electrónico de cualquier nueva comunicación por parte de la distribuidora.
    </p>
    <p>Quedamos a tu disposición para cualquier duda o consulta.</p>
    Un saludo,<br>
    <br>
    Equipo de Som Energia<br>
    <a href="mailto:modifica@somenergia.coop">modifica@somenergia.coop</a><br>
    <a href="https://www.somenergia.coop/es/">www.somenergia.coop</a>
</%def>
