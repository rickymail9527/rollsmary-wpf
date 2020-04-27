using System;

namespace SMSEngine.Models {    

    public class SMSStage2Model {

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

        /// <summary>
        /// If True, Activate. If False, Empty Template
        /// </summary>
        public string wPreCondition { get; set; }

        public string wIfCondition { get; set; }

        public string wIfTrueTemplateValue { get; set; }

        public string wIfFalseTemplateValue { get; set; }

        public string IfTrueTemplateFunctionCall { get; set; }

        public string IfFalseTemplateFunctionCall { get; set; }

        public string FinalTemplateFunctionCall { get; set; }

        /// <summary>
        /// Can be an expression or a function call
        /// </summary>
        public string wL2FunctionCall { get; set; }

        //public string L2CalcResultType { get; set; }
        public string wL3FormatCode { get; set; }

        /// <summary>
        /// Prepend Text in front of the template if precondition met and after processing
        /// </summary>
        public string wPostPrependText { get; set; }

        /// <summary>
        /// Append Text after the template if precondition met and after processing
        /// </summary>
        public string wPostAppendText { get; set; }
    }
}