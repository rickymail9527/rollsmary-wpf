using System;

namespace SMSEngine.Models {

    public class SMSStage3Model {

        public long RowID { get; set; }

        public string wTemplateType {
            get {
                return TemplateTypeEnum.ToString();
            }
            set {
                __TemplateTypeEnum = GetTemplateType(value);
            }
        }

        public TemplateType GetTemplateType(string pTemplateTypeName) {
            return (TemplateType)Enum.Parse(typeof(TemplateType), pTemplateTypeName);
        }

        private TemplateType __TemplateTypeEnum;

        public TemplateType TemplateTypeEnum {
            get {
                return __TemplateTypeEnum;
            }
            set {
                __TemplateTypeEnum = value;
            }
        }

        public string wLang { get; set; }

        public RecipientType wRecipientType { get; set; }

        public string wTemplateName { get; set; }

        public string wTemplateDesc { get; set; }

        public string wValue { get; set; }
    }
}