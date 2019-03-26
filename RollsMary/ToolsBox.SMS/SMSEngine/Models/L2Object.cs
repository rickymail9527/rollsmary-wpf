using System;
using System.Collections.Generic;
using System.Linq;

namespace SMSEngine.Models {

    public class L2Object {
        private string __TemplateSection;

        public string TemplateSection {
            get {
                return __TemplateSection;
            }
            set {
                __L2ObjectType = DetermineL2ObjectType(value);
                __TemplateSection = value;
            }
        }

        public bool IsTag {
            get {
                string innerString = UnTemplateName(TemplateSection);
                return (TemplateSection.StartsWith("<") && TemplateSection.EndsWith(">") && !innerString.Contains("<") && !innerString.Contains(">"));
            }
        }

        private TType __L2ObjectType;

        public void SetL2ObjectType(TType pTType) {
            __L2ObjectType = pTType;
        }

        public TType L2ObjectType {
            get {
                return __L2ObjectType;
            }
        }

        public string PreCondition { get; set; }

        /// <summary>
        /// For L2ObjectType == wDataType only, otherwise, it will be null.
        /// </summary>
        public dynamic Value { get; set; }

        public string Lang { get; set; }

        public TemplateType TemplateType { get; set; }

        public Dictionary<string, object> Data { get; set; }

        public Dictionary<string, Delegate> FuncDict { get; set; }

        public L2Object(string pLang, TemplateType pTemplateType, Dictionary<string, object> pData, Dictionary<string, Delegate> pFuncDict = null) {
            Lang = pLang;
            TemplateType = pTemplateType;
            Data = pData;
            pFuncDict = pFuncDict ?? new Dictionary<string, Delegate>();
            FuncDict = pFuncDict;
        }

        public TType DetermineL2ObjectType(string t) {
            bool isTemplate = false;
            bool preConditionResult = false;
            TType result = TType.wDataType;

            if (!string.IsNullOrEmpty(PreCondition)) {
                //var interpreter = new Interpreter(InterpreterOptions.DefaultCaseInsensitive);
                //Lambda pe = interpreter.Parse(PreCondition, new Parameter("Context", typeof(Dictionary<string, dynamic>)));
                //var preConditionResult = (bool)pe.Invoke(Context);
                preConditionResult = SMSEngineCore.EvaluateBoolean(Data, PreCondition, FuncDict);

                if (preConditionResult == false) {
                    result = TType.wL2Finished;
                    Value = "";
                }
            }

            isTemplate = t.StartsWith("<");
            if (isTemplate) {
                var unTemplateName = UnTemplateName(t);
                if (unTemplateName.StartsWith("wtxt", StringComparison.InvariantCultureIgnoreCase)) {
                    result = TType.wL2Finished;
                }
                else if (unTemplateName.StartsWith("w2", StringComparison.InvariantCultureIgnoreCase) ||
                    unTemplateName.StartsWith("wNowDate", StringComparison.InvariantCultureIgnoreCase) ||
                    unTemplateName.StartsWith("wNowDateTime", StringComparison.InvariantCultureIgnoreCase)) {
                    result = TType.w2PlaceHolderType;
                }
                else {
                    result = TType.wDataType;
                    //throw new ArgumentException("Not Expected Type: " + t);
                }
            }
            else {
                result = TType.wL2Finished;
            }
            return result;
        }

        public static string UnTemplateName(string pWrapTemplateName) {
            if (pWrapTemplateName.StartsWith("<")) {
                pWrapTemplateName = pWrapTemplateName.Remove(0, 1);
            }
            if (pWrapTemplateName.EndsWith(">")) {
                pWrapTemplateName = pWrapTemplateName.Remove(pWrapTemplateName.Length - 1);
            }

            return pWrapTemplateName.TrimStart('<').TrimEnd('>');
        }

        public static string WrapTemplateName(string pUnTemplateName) {
            if (pUnTemplateName.StartsWith("<"))
                return pUnTemplateName;
            else
                return '<' + pUnTemplateName + '>';
        }

        public void L2Calc(IEnumerable<SMSStage2Model> ptl2List) {
            //bool preConditionResult = true;
            //bool ifConditionResult = true;

            if (this.L2ObjectType != TType.wL2Finished && this.IsTag) {
                SMSStage2Model a = ptl2List.Where(r => r.wTemplateName == UnTemplateName(this.TemplateSection)).FirstOrDefault();
                if (a == null) {
                    Value = "!MissingTemplate: " + this.TemplateSection + "!";
                }
                else {
                    //ifConditionResult = SmsEngine.EvaluateBoolean(Data, IfCondition);

                    if (!string.IsNullOrWhiteSpace(a.wL2FunctionCall)) {
                        try {
                            Value = SMSEngineCore.EvaluateDynamic(Data, a.wL2FunctionCall, SMSEngineCore.GetFuncDict());
                        }
                        catch (Exception) {
                            Value = "!MissingValue: " + a.wL2FunctionCall + "!";
                        }
                    }
                }
                this.__L2ObjectType = TType.wL2CalcFinished;
            }
        }

        public string L3Format(IEnumerable<SMSStage2Model> ptl2List, IEnumerable<SMSStage3Model> ptl3List) {
            string result = "";
            string unTemplateName = UnTemplateName(this.TemplateSection);
            SMSStage3Model aTemplate, altTemplate;

            if (this.L2ObjectType == TType.wL2Finished || this.L2ObjectType == TType.wL2CalcFinished) {
                if (unTemplateName.StartsWith("wtxt")) {
                    List<SMSStage3Model> aList = ptl3List.Where(r => (this.TemplateType.ToString() == (r.wTemplateType) || this.TemplateType == TemplateType.GLOBAL) && (r.wTemplateName == unTemplateName || ("w" + r.wTemplateName).Equals(unTemplateName)) && r.wLang == Lang).ToList();

                    //Find template with specific template type
                    aTemplate = aList.Where(r => r.TemplateTypeEnum != TemplateType.GLOBAL).FirstOrDefault();
                    if (aTemplate == null) {
                        aTemplate = aList.Where(r => r.TemplateTypeEnum == TemplateType.GLOBAL).FirstOrDefault();
                    }

                    var b = ptl3List.Where(r => this.TemplateType.ToString() == (r.wTemplateType) || this.TemplateType == TemplateType.GLOBAL);
                    var c = b.Where(r => unTemplateName.EndsWith(r.wTemplateName));

                    if (aTemplate == null) {
                        //result = LanguageUtils.GetTranslateString(unTemplateName, Lang);
                        //if (result == null)
                        //{
                        //    result = LanguageUtils.GetTranslateString(unTemplateName.Substring(1), Lang);
                        //}

                        if (result == null) {
                            //Fallback language started
                            //Fallback language to zh-TW Specific Template Type
                            List<SMSStage3Model> altList = ptl3List.Where(r => (this.TemplateType.ToString() == (r.wTemplateType) || this.TemplateType == TemplateType.GLOBAL) && (r.wTemplateName == unTemplateName || ("w" + r.wTemplateName).Equals(unTemplateName)) && r.wLang == "zh-TW").ToList();
                            //Find Fallback language with specific template type
                            altTemplate = altList.Where(r => r.TemplateTypeEnum != TemplateType.GLOBAL).FirstOrDefault();

                            if (altTemplate == null) {
                                //Fallback language to zh-TW Global template
                                altTemplate = altList.Where(r => r.TemplateTypeEnum == TemplateType.GLOBAL).FirstOrDefault();
                            }

                            if ((altTemplate != null) && (altTemplate.wValue != null)) {
                                result = altTemplate.wValue;
                                this.SetL2ObjectType(TType.wL3Finished);
                            }
                            else if (altTemplate == null) {
                                result = "!Alt-NullL3Template: " + Lang + ":" + this.TemplateSection + "!";
                                this.SetL2ObjectType(TType.wL3Finished);
                            }
                            else if (altTemplate.wValue == null) {
                                result = "!Alt-Spec-NullL3Template: " + Lang + ":" + this.TemplateSection + "!";
                                this.SetL2ObjectType(TType.wL3Finished);
                            }
                            //Fallback language ended
                        }
                        if (result == null) {
                            result = "!MissingL3Template: " + Lang + ":" + this.TemplateSection + "!";
                        }
                        this.SetL2ObjectType(TType.wL3Finished);
                    }
                    else if (aTemplate.wValue == null) {
                        result = "!NullL3Template: " + Lang + ":" + this.TemplateSection + "!";
                        this.SetL2ObjectType(TType.wL3Finished);
                    }
                    else {
                        result = aTemplate.wValue;
                        this.SetL2ObjectType(TType.wL3Finished);
                    }
                }
                else {
                    if (this.TemplateSection.StartsWith("<")) {
                        SMSStage2Model a = ptl2List.Where(r => (this.TemplateType.ToString().StartsWith(r.wTemplateType) || r.TemplateTypeEnum == TemplateType.GLOBAL) && r.wTemplateName == unTemplateName && (r.wLang == Lang || r.wLang == "GLOBAL")).FirstOrDefault();
                        if (a == null) {
                            result = "!MissingTemplate: " + this.TemplateSection + "!";
                            this.SetL2ObjectType(TType.wL3Finished);
                        }
                        else {
                            if (string.IsNullOrWhiteSpace(a.wL3FormatCode)) {
                                if (Value == null) {
                                    result = (a.wPostPrependText ?? "") + "" + (a.wPostAppendText ?? "");
                                    //or throw error;
                                }
                                else {
                                    result = (a.wPostPrependText ?? "") + Value.ToString() + (a.wPostAppendText ?? "");
                                }
                                this.SetL2ObjectType(TType.wL3Finished);
                            }
                            else {
                                if (Value == null) {
                                    result = (a.wPostPrependText ?? "") + "" + (a.wPostAppendText ?? "");
                                    //or throw error;
                                }
                                else {
                                    try {
                                        result = (a.wPostPrependText ?? "") + Value.ToString(a.wL3FormatCode ?? "") + (a.wPostAppendText ?? "");
                                    }
                                    catch (Exception) {
                                        result = "!InvalidTemplate: " + (Value == null ? Value.ToString() : "") + " with Format: " + (a.wL3FormatCode ?? "") + "!";
                                    }
                                }
                                this.SetL2ObjectType(TType.wL3Finished);
                            }
                        }
                    }
                    else {
                        //Plain Text
                        result = this.TemplateSection;
                        this.SetL2ObjectType(TType.wL3Finished);
                    }
                }
            }
            else {
                result = "!UnfinishTemplate: " + this.TemplateSection + "!";
            }
            return result;
        }
    }
}