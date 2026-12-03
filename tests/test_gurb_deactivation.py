# -*- coding: utf-8 -*-
import os
import unittest

from mako.template import Template
import yaml

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class Record(object):
    def __init__(self, **values):
        self.__dict__.update(values)


class ModelData(object):
    def get_object_reference(self, cursor, uid, module, name):
        return (module, name)


class Templates(object):
    def read(self, cursor, uid, ids, fields):
        return [{'def_body_text': ids[0]}]


class Pool(object):
    def get(self, name):
        return {'ir.model.data': ModelData(), 'poweremail.templates': Templates()}[name]


class GurbDeactivationTest(unittest.TestCase):
    def test_body_and_subject_in_both_languages(self):
        template_path = os.path.join(ROOT, 'input', 'correu-gurbDeactivation.mako')
        with open(template_path + '.yaml') as header_file:
            headers = yaml.safe_load(header_file)
        body = Template(filename=template_path, input_encoding='utf-8')
        for lang, sentence, subject in [
            ('ca_ES', u'baixa del servei GURB s’ha fet efectiva', u'Baixa del procés'),
            ('es_ES', u'baja del servicio GURB se ha hecho efectiva', u'Baja del proceso'),
        ]:
            partner = Record(name='Anna', lang=lang)
            group = Record(name='Projecte 1234')
            obj = Record(partner_id=partner, end_date='2026-03-05', pool=Pool(),
                         _cr=None, _uid=1, cups_id=Record(name='ES123456789'),
                         gurb_cau_id=Record(gurb_group_id=group))
            rendered = body.render_unicode(object=obj)
            self.assertIn(sentence, rendered)
            self.assertIn('05/03/2026', rendered)
            self.assertIn('mailto:gurb@somenergia.coop', rendered)
            self.assertIn('common_template_header', rendered)
            self.assertIn('common_template_footer', rendered)
            rendered_subject = Template(headers['subject_translations'][lang]).render_unicode(object=obj)
            self.assertIn(subject, rendered_subject)
            self.assertIn('Projecte 1234', rendered_subject)
            self.assertIn('ES123456789', rendered_subject)
            default_subject = Template(headers['subject']).render_unicode(object=obj)
            self.assertEqual(rendered_subject, default_subject)


if __name__ == '__main__':
    unittest.main()
