<%
    from mako.template import Template

    def render(text_to_render, object_):
        templ = Template(text_to_render)
        return templ.render_unicode(
            object=object_,
            format_exceptions=True
        )

    t_obj = object.pool.get('poweremail.templates')
    md_obj = object.pool.get('ir.model.data')

    template_header_id = md_obj.get_object_reference(object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_header_v2')[1]
    template_footer_id = md_obj.get_object_reference(object._cr, object._uid, 'som_poweremail_common_templates', 'common_template_footer_v2')[1]
    plantilla_header = render(t_obj.read(object._cr, object._uid, [template_header_id], ['def_body_text'])[0]['def_body_text'], object)
    plantilla_footer = render(t_obj.read(object._cr, object._uid, [template_footer_id], ['def_body_text'])[0]['def_body_text'], object)
    email_o = object.pool.get('report.backend.mailcanvipreus.eie')
    data = email_o.get_data(object._cr, object._uid, object.id, context={'lang': object.partner_id.lang})

    contracte = data['contract']
    dades_index = data['dades_index']
    ca = data['lang'] == 'ca_ES'
    pol_obj = object.pool.get('giscedata.polissa')
    impostos = pol_obj.get_simplified_taxes(
        object._cr, object._uid, object.polissa_id.id, context={'lang': data['lang']}
    )
    tipus_impost = 'IGIC' if 'IGIC' in impostos else 'IVA'
    percentatge_impost = '{:g}'.format(impostos[tipus_impost] * 100).replace('.', ',')
%>

${plantilla_header}

<!-- MAILDEV_CODE: ${contracte['numero'] | h} -->

% if ca:
    <p>
      <strong>Contracte Som Energia nº ${contracte['numero'] | h}</strong><br/>
      <strong>CUPS: ${contracte['cups'] | h}</strong><br/>
      <strong>Titular: ${contracte['titular'] | h}</strong>
    </p>
    <p>Hola,</p>
    <p>Ens posem en contacte amb vosaltres per informar-vos que <strong>a partir de l’1 de gener de 2027 renovarem el contracte amb la tarifa indexada empresa</strong> que teniu contractada actualment i que <strong>actualitzarem el preu de la franja de la cooperativa,</strong> que correspon al nostre marge.</p>
    <p>Vols conèixer-ne tots els detalls? Llegeix l'article sencer <a target="_blank" href="https://www.somenergia.coop/ca/actualitat/tarifes-sector-electric/actualizacio-tarifes-1-gener?mtm_campaign=canvi_tarifes&amp;mtm_source=tarifes&amp;mtm_medium=email&amp;lead_tag=canvi_tarifes">aquí</a>.</p>
    <p>A continuació et detallem els canvis.</p>

    <h1>Actualització de la franja de la cooperativa</h1>
    <p>En la <strong>tarifa indexada empresa</strong> personalitzem el preu de la franja de la cooperativa (la variable F de la fórmula indexada que podeu consultar al <a target="_blank" href="https://www.somenergia.coop/ca/serveis/com-calculem-el-preu">nostre web</a>) segons el vostre ús d’energia anual. Per això, un cop a l’any, revisem el vostre ús d’energia dels últims dotze mesos i ajustem el preu de la franja: si heu augmentat l’ús d’energia, el valor d’aquesta variable es redueix, i a la inversa, si el vostre ús ha disminuït, el seu valor s’incrementa.</p>
    <p>Per al vostre contracte, actualment la franja és de ${dades_index['f_antiga_kwh']} €/kWh i a partir de l’1 de gener serà de: <strong>${dades_index['f_nova_kwh']} €/kWh.</strong></p>
    <p>Aquest preu està calculat tenint en compte el vostre ús d’energia dels últims dotze mesos: <strong>${dades_index['conany']} kWh.</strong></p>

    <h1>Estimació orientativa</h1>
    <p>Tal com estableix la normativa, hem realitzat una <strong>estimació del cost anual d’energia i potència amb la nova franja.</strong> Tenint en compte l’ús de l’últim any, el cost per als pròxims dotze mesos amb la franja actual seria de ${dades_index['import_total_anual_antiga_amb_impost']} €, mentre que amb la nova franja seria de ${dades_index['import_total_anual_nova_amb_impost']} €. En tots dos casos, l’estimació inclou el ${percentatge_impost}% d’${tipus_impost} i el 5,11% de l’impost especial de l’electricitat.</p>

    <h1>Actualització de peatges i càrrecs</h1>
    <p>Aprofitem per recordar-vos que el govern també sol actualitzar els conceptes regulats de la factura (peatges i càrrecs) l’1 de gener. Així doncs, i tal com està establert, si hi ha alguna actualització, l’aplicarem automàticament. Aquests canvis no solen suposar modificacions substancials de la factura.</p>

    <h3 style="font-size: 16px">Informació legal</h3>
    <p class="p-legal">La <a target="_blank" href="https://back.somenergia.coop/storage/app/media/DOCS/legal/ca/CCGG/Condicions-Generals-contracte-subministrament-energia-electrica-SomEnergia.pdf">clàusula contractual de les Condicions Generals</a> que ens autoritza a fer aquest canvi de preus de la tarifa indexada és la clàusula 3.3.</p>
    <p class="p-legal">Pots accedir al comparador d’ofertes que elabora la Comissió Nacional dels Mercats i la Competència (CNMC) a través <a target="_blank" href="https://comparador.cnmc.gob.es/">d’aquest enllaç</a>. El comparador permet consultar i comparar les diferents ofertes vigents d’algunes de les comercialitzadores del mercat lliure. Tingues en compte que les tarifes de Som Energia no hi estan incloses.</p>
    <p class="p-legal">T’adjuntem en aquest correu el teu contracte actualitzat amb els nous preus. Si hi estàs d’acord, <strong>no cal que ens retornis el document signat</strong>, ja que l'actualització dels preus de les nostres tarifes s'aplica automàticament. Igualment, hem d’informar-te que si, per alguna raó, aquest canvi de preus et fes replantejar seguir amb aquesta tarifa, podries canviar-te de tarifa (<a target="_blank" href="https://ca.support.somenergia.coop/article/1344-modificacio-de-la-tarifa-de-periodes-a-indexada-i-dindexada-a-periodes">a través de la teva Oficina Virtual</a>), o podries donar de baixa el teu contracte amb nosaltres, bé comunicant-nos-ho directament enviant-nos una còpia del <a target="_blank" href="https://back.somenergia.coop/storage/app/media/DOCS/Desistiment_Plantilla_CAT.pdf">document de desistiment</a>, o bé mitjançant un canvi de comercialitzadora. Et recordem que a la cooperativa no apliquem penalitzacions ni clàusules de permanència en cap moment. Així doncs, si decidissis marxar, només et facturaríem el consum realitzat fins al dia en què deixem de subministrar-te energia, amb els preus vigents a cada moment.</p>
    <br/>
    <br/>
    <p>Una salutació cordial,</p>
% else:
    <p>
      <strong>Contrato Som Energia nº ${contracte['numero'] | h}</strong><br/>
      <strong>CUPS: ${contracte['cups'] | h}</strong><br/>
      <strong>Titular: ${contracte['titular'] | h}</strong>
    </p>
    <p>Hola,</p>
    <p>Nos ponemos en contacto para informaros que <strong>a partir del 1 de enero de 2027 renovaremos el contrato con la tarifa indexada empresa</strong> que tenéis contratada actualmente y que <strong>actualizaremos el precio de la franja de la cooperativa,</strong> que corresponde a nuestro margen.</p>
    <p>¿Quieres conocer todos los detalles? Lee el artículo entero <a target="_blank" href="https://www.somenergia.coop/es/actualidad/tarifas-sector-electrico/actualizacion-tarifas-1-enero?mtm_campaign=cambio_tarifas&amp;mtm_source=tarifas&amp;mtm_medium=email&amp;lead_tag=cambio_tarifas">aquí</a>.</p>
    <p>A continuación te detallamos los cambios.</p>

    <h1>Actualización de la franja de la cooperativa</h1>
    <p>En la <strong>tarifa indexada empresa</strong> personalizamos el precio de la franja de la cooperativa (la variable F de la fórmula indexada que podéis consultar en <a target="_blank" href="https://www.somenergia.coop/es/servicios/como-calculamos-el-precio/">nuestra web</a>) según vuestro uso de energía anual. Por este motivo, una vez al año, revisamos vuestro uso de energía de los últimos doce meses y ajustamos el precio de la franja: si habéis aumentado vuestro uso, el valor de esta variable se reduce, y a la inversa, si vuestro uso ha disminuido, su valor se incrementa.</p>
    <p>Para vuestro contrato, actualmente la franja es de ${dades_index['f_antiga_kwh']} €/kWh y a partir del 1 de enero será de <strong>${dades_index['f_nova_kwh']} €/kWh.</strong></p>
    <p>Este precio está calculado teniendo en cuenta vuestro uso de energía de los últimos doce meses: <strong>${dades_index['conany']} kWh.</strong></p>

    <h1>Estimación orientativa</h1>
    <p>Tal como establece la normativa, hemos realizado una <strong>estimación del coste anual de la energía y la potencia con la nueva franja.</strong> Teniendo en cuenta el uso del último año, el coste para los próximos doce meses con la franja actual sería de ${dades_index['import_total_anual_antiga_amb_impost']} €, mientras que con la nueva franja sería de ${dades_index['import_total_anual_nova_amb_impost']} €. En ambos casos, la estimación incluye el ${percentatge_impost}% de ${tipus_impost} y el 5,11% del impuesto especial de la electricidad.</p>

    <h1>Actualización de peajes y cargos regulados</h1>
    <p>Aprovechamos para recordaros que el gobierno también suele actualizar los conceptos regulados de la factura (peajes y cargos) el 1 de enero. Así pues, si hay alguna actualización en estos conceptos, la aplicaremos automáticamente. Estos cambios no suelen suponer modificaciones sustanciales en la factura.</p>

    <h3 style="font-size: 16px">Información legal</h3>
    <p class="p-legal">La <a target="_blank" href="https://back.somenergia.coop/storage/app/media/DOCS/legal/es/CCGG/Condiciones-Generales-contrato-suministro-energia-electrica-SomEnergia.pdf">cláusula contractual de las Condiciones Generales</a> que nos autoriza a realizar este cambio de precios de la tarifa indexada es la cláusula 3.3.</p>
    <p class="p-legal">Puedes acceder al comparador de ofertas que elabora la Comisión Nacional de los Mercados y la Competencia (CNMC) a través de <a target="_blank" href="https://comparador.cnmc.gob.es/">este enlace</a>. El comparador permite consultar y comparar las distintas ofertas vigentes de algunas de las comercializadoras del mercado libre. Ten en cuenta que las tarifas de Som Energia no están incluidas.</p>
    <p class="p-legal">Te adjuntamos en este correo tu contrato actualizado con los nuevos precios. Si estás de acuerdo, <strong>no es necesario que nos devuelvas el documento firmado</strong>, puesto que la actualización de los precios de nuestras tarifas se aplica automáticamente. Igualmente, debemos informarte de que si, por alguna razón, este cambio de precios te hiciese replantear seguir con esta tarifa, podrías cambiarte de tarifa (<a target="_blank" href="https://es.support.somenergia.coop/article/1345-modificacion-de-la-tarifa-de-periodos-a-indexada-y-de-indexada-a-periodos">a través de tu Oficina Virtual</a>), o podrías dar de baja tu contrato con nosotros, bien comunicándolo directamente enviándonos una copia del <a target="_blank" href="https://back.somenergia.coop/storage/app/media/DOCS/Desistimiento_Plantilla_CAST.pdf">documento de desistimiento</a>, o bien mediante un cambio de comercializadora. Te recordamos que en la cooperativa no aplicamos penalizaciones ni cláusulas de permanencia en ningún momento. Así pues, si decidieras marcharte, sólo te facturaríamos el consumo realizado hasta el día en que dejamos de suministrarte energía, con los precios vigentes en cada momento.</p>
    <br/>
    <br/>
    <p>Un cordial saludo,</p>
% endif
${plantilla_footer}
