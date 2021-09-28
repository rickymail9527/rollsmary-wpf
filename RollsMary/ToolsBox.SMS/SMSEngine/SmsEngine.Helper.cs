using DynamicExpresso;
using SMSEngine.Dao;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace SMSEngine {

    public partial class SMSEngineCore {

        public static Dictionary<string, Delegate> GetFuncDict() {
            Func<dynamic, dynamic, dynamic> TestAdder1 = SCalc.TestAdder1;
            Func<string, string, List<SMSStage3Model>, string> GetTS = SCalc.GetTS;
            Func<decimal, decimal, decimal, decimal, decimal, decimal, bool, decimal> CapitalCalc = SCalc.CapitalCalc;
            Func<dynamic, int, dynamic> GetValueByBase = SCalc.GetValueByBase;
            Func<Action, bool> DoAction = SCalc.DoAction;
            Func<dynamic, string, dynamic, bool> SetExpando = SCalc.SetExpando;
            Func<dynamic, string, dynamic> GetExpando = SCalc.GetExpando;
            Func<dynamic, string, dynamic, bool> SetDict = SCalc.SetDict;
            Func<dynamic, string, dynamic> GetDict = SCalc.GetDict;
            Func<object, int> AsInt = SCalc.AsInt;
            Func<object, decimal> AsDecimal = SCalc.AsDecimal;
            Func<object, DateTime> AsDateTime = SCalc.AsDateTime;
            Func<string, decimal, string, string> CurrencyAmtToAmtCurrencyStr = SCalc.CurrencyAmtToAmtCurrencyStr;
            Func<string, decimal, string, string> CurrencyAmtToListStr = SCalc.CurrencyAmtToListStr;
            Func<string, string, string> TypeAmtToListStrLocal = SCalc.TypeAmtToListStrLocal;
            Func<string, decimal, string, string> IOUCurrencyAmtToListStr = SCalc.IOUCurrencyAmtToListStr;
            Func<string, decimal, string, string> IOUUpLevelCurrencyAmtToListStr = SCalc.IOUUpLevelCurrencyAmtToListStr;
            Func<string, decimal, string, string> IOUUpLevelCurrencyAmtToListStrNew = SCalc.IOUUpLevelCurrencyAmtToListStrNew;
            Func<decimal, string> formatAmtWithString = SCalc.formatAmtWithString;
            Func<decimal, string> formatHKGAmtWithString = SCalc.formatHKGAmtWithString;
            Func<string, string> CurruncyToLangStr = SCalc.CurruncyToLangStr;
            Func<string, string, string> ConvertUsrID = SCalc.ConvertUsrID;
            Func<DateTime, string, string, string> ConvertDateFormat = SCalc.ConvertDateFormat;
            Func<string, string, string> ConvertIOUReturnType = SCalc.ConvertIOUReturnType;
            Func<string, string> ConvertIOUReturnLst = SCalc.ConvertIOUReturnLst;
            Func<string, string> ConvertIOUReturnLstHKG = SCalc.ConvertIOUReturnLstHKG;

            return new Dictionary<string, Delegate>() {
                {"TestAdder1", TestAdder1},
                {"GetTS", GetTS},
                {"CurrencyAmtToAmtCurrencyStr", CurrencyAmtToAmtCurrencyStr },
                {"CurrencyAmtToListStr", CurrencyAmtToListStr},
                {"TypeAmtToListStrLocal", TypeAmtToListStrLocal},
                {"IOUCurrencyAmtToListStr", IOUCurrencyAmtToListStr},
                {"IOUUpLevelCurrencyAmtToListStr", IOUUpLevelCurrencyAmtToListStr},
                {"IOUUpLevelCurrencyAmtToListStrNew", IOUUpLevelCurrencyAmtToListStrNew},
                {"formatAmtWithString", formatAmtWithString},
                {"formatHKGAmtWithString", formatHKGAmtWithString},
                {"CurruncyToLangStr", CurruncyToLangStr},
                {"ConvertUsrID", ConvertUsrID},
                {"ConvertDateFormat", ConvertDateFormat},
                {"ConvertIOUReturnType", ConvertIOUReturnType},
                {"CapitalCalc", CapitalCalc},
                {"GetValueByBase", GetValueByBase},
                {"DoAction", DoAction},
                {"SetExpando", SetExpando},
                {"GetExpando", GetExpando},
                {"SetDict", SetDict},
                {"GetDict", GetDict},
                {"AsInt", AsInt},
                {"AsDecimal", AsDecimal},
                {"AsDateTime", AsDateTime},
                {"ConvertIOUReturnLst", ConvertIOUReturnLst},
                {"ConvertIOUReturnLstHKG", ConvertIOUReturnLstHKG}
            };
        }

        public List<SMSStage1Model> ReloadTemplateL1() {
            List<SMSStage1Model> ptl1List = DbHelper.GetmSMSLexL1().Select(r => new SMSStage1Model() {
                RowID = r.RowID,
                wLang = r.wLang,
                wRecipientType = (RecipientType)r.wRecipientType,
                wTemplateType = r.wTemplateType,
                wTemplateDesc = r.wTemplateDesc,
                wTemplateValue = r.wTemplateValue,
            }).ToList();
            return ptl1List;
        }

        public List<mSMSLexL2> ReloadRuleL2UnExpanded() {
            var dv2List = DbHelper.GetmSMSLexL2();
            return dv2List;
        }

        /// <summary>
        /// Expands Recipient
        /// </summary>
        /// <returns></returns>
        public List<SMSStage2Model> ReloadTemplateL2() {
            var dv2List = ReloadRuleL2UnExpanded();
            List<SMSStage2Model> ptl2List = new List<SMSStage2Model>();
            foreach (var dv2 in dv2List) {
                var matchTemplateList = TemplateTypeExpand(dv2.wTemplateType);
                if (!dv2.wRecipientType.HasValue) {
                    throw new ArgumentNullException("column: wRecipientType, RowId:" + dv2.RowID);
                } else {
                    ptl2List.AddRange(matchTemplateList.Select(r => new SMSStage2Model() {
                        RowID = dv2.RowID,
                        wLang = dv2.wLang,
                        wRecipientType = (RecipientType)dv2.wRecipientType,
                        wTemplateName = dv2.wTemplateName,
                        TemplateTypeEnum = r,
                        wPreCondition = dv2.wPreCondition,
                        wIfCondition = dv2.wIfCondition,
                        wIfTrueTemplateValue = dv2.wIfTrueTemplateValue,
                        wIfFalseTemplateValue = dv2.wIfFalseTemplateValue,
                        wL2FunctionCall = dv2.wL2FunctionCall,
                        wL3FormatCode = dv2.wL3FormatCode,
                        wPostPrependText = dv2.wPostPrependText,
                        wPostAppendText = dv2.wPostAppendText,
                    }));
                }
            }
            return ptl2List;
        }

        public List<SMSStage3Model> ReloadTemplateL3() {
            var dv3List = DbHelper.GetmSMSLexL3();
            List<SMSStage3Model> ptl3List = new List<SMSStage3Model>();
            foreach (var dv3 in dv3List) {
                var matchTemplateList = TemplateTypeExpand(dv3.wTemplateType);
                if (matchTemplateList.Count > 0) {
                    ptl3List.AddRange(matchTemplateList.Select(r => new SMSStage3Model() {
                        RowID = dv3.RowID,
                        wLang = dv3.wLang,
                        wRecipientType = (RecipientType)dv3.wRecipientType,
                        wTemplateName = dv3.wTemplateName,
                        TemplateTypeEnum = r,
                        wTemplateDesc = dv3.wTemplateDesc,
                        wValue = dv3.wValue,
                    }));
                }
            }
            return ptl3List;
        }

        public static dynamic EvaluateDynamic(Dictionary<string, object> pData, string pExpression, Dictionary<string, Delegate> pFuncDict) {
            dynamic result = false;
            if (!string.IsNullOrEmpty(pExpression)) {
                try {
                    var interpreter = new Interpreter();
                    foreach (var func in pFuncDict) {
                        interpreter.SetFunction(func.Key, (Delegate)func.Value);
                    }
                    var paramsList2 = pData.Select(r => new Parameter(r.Key, r.Value)).ToArray();
                    result = interpreter.Eval(pExpression, paramsList2);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return result;
        }

        public static bool EvaluateBoolean(Dictionary<string, object> pData, string pExpression, Dictionary<string, Delegate> pFuncDict) {
            bool conditionResult = true;
            if (!string.IsNullOrEmpty(pExpression)) {
                conditionResult = false;
                var interpreter = new Interpreter();
                foreach (var func in pFuncDict) {
                    interpreter.SetFunction(func.Key, (Delegate)func.Value);
                }
                var paramsList2 = pData.Select(r => new Parameter(r.Key, r.Value)).ToArray();
                conditionResult = (bool)interpreter.Eval(pExpression, paramsList2);
            }
            return conditionResult;
        }

        public static void EvaluateAction(Dictionary<string, object> pData, string pExpression, Dictionary<string, Delegate> pFuncDict) {
            if (!string.IsNullOrEmpty(pExpression)) {
                var interpreter = new Interpreter();
                foreach (var func in pFuncDict) {
                    interpreter.SetFunction(func.Key, (Delegate)func.Value);
                    //interpreter.SetFunction("nonce", (Delegate)func.Value);
                }
                //Action class won't work. Tried.
                interpreter.Reference(typeof(Action));

                var paramsList2 = pData.Select(r => new Parameter(r.Key, r.Value)).ToArray();
                interpreter.Eval(pExpression, paramsList2);
            }
        }

        private List<string> __TemplateStartWithList;

        /// <summary>
        /// Return a list of
        /// </summary>
        /// <param name="pStr"></param>
        /// <returns></returns>
        public List<TemplateType> TemplateTypeExpand(string pStr) {
            List<string> GeneralTemplateCategoryList = new List<string>() {
                "SMS_OPERATE"
            };
            List<TemplateType> templateTypeList = new List<TemplateType>();
            if (pStr == "GLOBAL" || string.IsNullOrWhiteSpace(pStr)) {
                templateTypeList.Add(TemplateType.GLOBAL);
            } else {
                if (__TemplateStartWithList == null) {
                    __TemplateStartWithList = Enum.GetNames(typeof(TemplateType)).ToList();
                }
                if (GeneralTemplateCategoryList.Contains(pStr)) {
                    templateTypeList = __TemplateStartWithList.Where(r => r.StartsWith(pStr)).Select(r => (TemplateType)Enum.Parse(typeof(TemplateType), r)).ToList();
                } else {
                    TemplateType type1;
                    bool isSuccess = Enum.TryParse<TemplateType>(pStr, out type1);
                    if (isSuccess) {
                        templateTypeList.Add(type1);
                    } else {
                        //failed
                        Debug.WriteLine("TemplateTypeExpand: Error TemplateType " + pStr);
                    }
                }
            }
            return templateTypeList;
        }

        /// <summary>
        /// Since DynamicExpresso does not support assignment and expression that are actions.
        /// A tranform function to rewrite assignment statements is used before putting them into DynamicExpresso.
        /// </summary>
        /// <param name="pStr">A string that may contains a globalvar assignment</param>
        /// <returns></returns>
        public string TransformFC(string pStr) {
            string midstr = "", endstr = "", result = pStr;
            string vStr = pStr;
            if (vStr.StartsWith("globalvar.")) {
                vStr = vStr.Substring("globalvar.".Length);
            }
            var enterPos = vStr.IndexOf('=');
            if (enterPos >= 0) {
                midstr = vStr.Substring(0, enterPos).Trim();
                endstr = vStr.Substring(enterPos).Substring(1).Trim();
            }

            if (!string.IsNullOrEmpty(midstr) && !string.IsNullOrEmpty(endstr)) {
                result = "globalvar.GlobalSet(\"" + midstr + "\", " + endstr + ")";
            } else {
                result = pStr;
            }
            return result;
        }

        //public static TypeRegistry GetAllRegistryType(dynamic pData)
        //{
        //    var registry = new TypeRegistry();
        //    if (!registry.Keys.Contains("SCalc"))
        //    {
        //        registry.RegisterType("SCalc", typeof(SCalc));
        //        registry.RegisterType("DateTime", typeof(DateTime));
        //        registry.RegisterType("spqGetSMSOperateCustStatusResult", typeof(spqGetSMSOperateCustStatusResult));
        //    }
        //    if (registry.Keys.Contains("Data"))
        //    {
        //        registry.Remove("Data");
        //    }
        //    registry.RegisterSymbol("Data", pData);
        //    return registry;
        //}
    }
}