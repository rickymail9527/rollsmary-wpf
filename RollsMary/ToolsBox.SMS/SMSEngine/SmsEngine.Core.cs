using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using Newtonsoft.Json;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;

//using Roslyn.Scripting.CSharp;

namespace SMSEngine {
    //public enum TransFuncType
    //{
    //    GetMessageByItemCodeF
    //}

    public partial class SMSEngineCore : IDisposable {

        public List<SMSStage1Model> TemplateLv1Lst { get; set; }

        public List<SMSStage2Model> TemplateLv2Lst { get; set; }

        public List<SMSStage3Model> TemplateLv3Lst { get; set; }

        public static Dictionary<string, Delegate> FuncDict;

        public SMSEngineCore() {
            //ReloadRules();
        }

        public void Dispose() {
            TemplateLv1Lst = null;
            TemplateLv2Lst = null;
            TemplateLv3Lst = null;
        }

        public void ReloadTemplates() {
            TemplateLv1Lst = ReloadTemplateL1();
            TemplateLv2Lst = ReloadTemplateL2();
            TemplateLv3Lst = ReloadTemplateL3();
            if (FuncDict == null)
                FuncDict = GetFuncDict();
        }

        public void SetRules(List<SMSStage1Model> pLv1Lst, List<SMSStage2Model> pLv2Lst, List<SMSStage3Model> pLv3Lst) {
            TemplateLv1Lst = pLv1Lst;
            TemplateLv2Lst = pLv2Lst;
            TemplateLv3Lst = pLv3Lst;
            if (FuncDict == null)
                FuncDict = GetFuncDict();
        }

        public SMSEngineCore(List<SMSStage1Model> pLv1Lst, List<SMSStage2Model> ptl2Lst, List<SMSStage3Model> ptl3Lst) {
            TemplateLv1Lst = pLv1Lst;
            TemplateLv2Lst = ptl2Lst;
            TemplateLv3Lst = ptl3Lst;
            if (FuncDict == null)
                FuncDict = GetFuncDict();
        }

        public SMSEbola SMSEngineProcess(SMSEbola pSMS, List<SMSEbola> pSMSProcessStepList) {
            if (pSMS.RecipientType == RecipientType.GLOBAL) {
                throw new ArgumentException("RecipientType cannot be Global. Global is for wildcard in db only.");
            }
            if (pSMS.Lang == "GLOBAL") {
                throw new ArgumentException("Lang cannot be Global. Global is for wildcard in db only.");
            }

            pSMS = SMSEngineL1(pSMS);

            if (pSMSProcessStepList != null)
                pSMSProcessStepList.Add(pSMS);

            pSMS = SMSEngineL2(pSMS, pSMSProcessStepList);
            pSMS = SMSEngineL3(pSMS);

            if (pSMSProcessStepList != null)
                pSMSProcessStepList.Add(pSMS);

            pSMS = SmsEngineL4(pSMS);

            if (pSMSProcessStepList != null)
                pSMSProcessStepList.Add(pSMS);

            return pSMS;
        }

        #region SmsEngineL1

        public SMSStage1Model FindTemplate(TemplateType pTemplateType, RecipientType pRecipientType, string pSmsLang) {
            SMSStage1Model _l1 = null;
            IEnumerable<SMSStage1Model> l1tlList = TemplateLv1Lst.Where(k => pTemplateType.ToString() == (k.TemplateTypeEnum.ToString()) && (k.wLang == pSmsLang || k.wLang == "GLOBAL") && (k.wRecipientType == pRecipientType || k.wRecipientType == RecipientType.GLOBAL));

            var l1tlrList = l1tlList.Where(k => k.wRecipientType == pRecipientType);
            if (l1tlrList.Count() > 0) {
                _l1 = l1tlrList.FirstOrDefault();
            }
            else {
                l1tlrList = l1tlList.Where(k => k.wRecipientType == RecipientType.GLOBAL);
                _l1 = l1tlrList.FirstOrDefault();
            }
            return _l1;
        }

        public SMSEbola SMSEngineL1(SMSEbola pSms) {
            try {
                List<string> _langTryList = new List<string>();
                SMSStage1Model _l1 = null;

                _langTryList.Add(pSms.Lang);
                _l1 = FindTemplate(pSms.TemplateType, pSms.RecipientType, pSms.Lang);

                if (_l1 == null) {
                    //Fallback language
                    foreach (var vLang in Enum.GetNames(typeof(LangList)).Select(r => r.Replace("_", "-"))) {
                        if (!_langTryList.Contains(vLang)) {
                            _langTryList.Add(vLang);
                            _l1 = FindTemplate(pSms.TemplateType, pSms.RecipientType, vLang);
                            if (_l1 != null) {
                                //Adjust the missing language to fallback language
                                pSms.Lang = _l1.wLang;
                                break;
                            }
                        }
                    }
                }

                if (_l1 == null) //No such template
                {
                    throw new ArgumentNullException("Missing TemplateLex1Db where TemplateType:" + pSms.TemplateType + ", Lang" + pSms.Lang);
                }

                pSms.GlobalVar.Lang = pSms.Lang;
                pSms.l1 = _l1;

                pSms.Data.Add("l3", TemplateLv3Lst.Where(r => (pSms.TemplateType.ToString() ==
                                                        (r.wTemplateType)
                                                            || pSms.TemplateType == TemplateType.GLOBAL)
                                                            && (r.wRecipientType == pSms.RecipientType
                                                            || r.wRecipientType == RecipientType.GLOBAL)
                                                        && r.wLang == pSms.Lang).ToList());

                pSms.L2ObjectList = StringTemplateToL2Object(_l1.wTemplateValue, pSms.TemplateType, pSms.Lang, pSms.Data);

                pSms.DebugStageListAdd(new DebugStage() {
                    Stage = 1,
                    Content = string.Join("", pSms.L2ObjectList.Select(r => r.Value ?? r.TemplateSection))
                });

                return pSms;
            }
            catch (Exception) {
                return pSms;
            }
        }

        private List<L2Object> StringTemplateToL2Object(string pStringTemplate, TemplateType pTemplateType, string pSmsLang, dynamic pData) {
            var _l2StringList = GetSectionedInput(pStringTemplate);

            var _l2ObjectList = _l2StringList.Select(st => new L2Object(pSmsLang, pTemplateType, pData) {
                TemplateSection = st,
                Lang = pSmsLang,
                FuncDict = FuncDict,
                //Value = null
            }).ToList();

            return _l2ObjectList;
        }

        public List<string> GetSectionedInput(string pIn) {
            List<string> _tokenList = new List<string>();
            string _tokenTemp = "";
            bool _isScanningExpression = false;
            foreach (char c in pIn) {
                if (c == '<') {
                    if (!_isScanningExpression) {
                        if (!_tokenTemp.Equals("<") && !string.IsNullOrEmpty(_tokenTemp))
                            _tokenList.Add(_tokenTemp);
                        _tokenTemp = "<";
                    }
                    _isScanningExpression = true;
                }
                else if (c == '>') {
                    _tokenTemp += c;
                    if (!_tokenTemp.Equals("<"))
                        _tokenList.Add(_tokenTemp);
                    _isScanningExpression = false;
                    _tokenTemp = "";
                }
                else {
                    _tokenTemp += c;
                }
            }

            if (!_tokenTemp.StartsWith("<"))
                _tokenList.Add(_tokenTemp);

            return _tokenList;
        }

        #endregion SmsEngineL1

        #region SmsEngineL2

        public SMSEbola SMSEngineL2(SMSEbola pSMS, List<SMSEbola> pSMSProcessStepList, bool pIsStepping = false) {
            IEnumerable<SMSStage2Model> _l2List = null;
            int _loopCount = 0;

            if (pSMS.l2List != null) {
                _l2List = pSMS.l2List;
            }
            else {
                _l2List = TemplateLv2Lst.Where(k => (k.TemplateTypeEnum == pSMS.TemplateType
                                                || k.TemplateTypeEnum == TemplateType.GLOBAL)
                                            && (k.wLang == pSMS.Lang || k.wLang == "GLOBAL")
                                            && (k.wRecipientType == pSMS.RecipientType
                                                || k.wRecipientType == RecipientType.GLOBAL));

                var l2Lista = TemplateLv2Lst.Where(r => r.TemplateTypeEnum == TemplateType.SMS_OPERATE_OPEN && r.wTemplateName == "wOperateSeqNo");
                var l2Listb = _l2List.Where(r => r.TemplateTypeEnum == TemplateType.SMS_OPERATE_OPEN && r.wTemplateName == "wOperateSeqNo");
                pSMS.l2List = _l2List;
            }

            if (_l2List == null || _l2List.Count() == 0) {
                throw new ArgumentNullException("Missing TemplateLex2Db where TemplateType:" + pSMS.TemplateType + ", Lang" + pSMS.Lang);
            }

            pSMS.l2List = _l2List;

            do {
                pSMS = SmsEngineL2Calc(pSMS, pIsStepping);

                if (pSMSProcessStepList != null)
                    pSMSProcessStepList.Add(pSMS);

                if (!(pSMS.IsDataTagPresent || pSMS.IsW2TagPresent))
                    break;

                pSMS = SMSEngineL2W2Expand(pSMS, pIsStepping);

                if (pSMSProcessStepList != null)
                    pSMSProcessStepList.Add(pSMS);

                _loopCount++;

                if (_loopCount > 20) {
                    throw new ApplicationException("Loop Count exceeded.");
                }
            } while (((pSMS.IsDataTagPresent || pSMS.IsW2TagPresent) && !pIsStepping) || _loopCount <= 10);
            return pSMS;
        }

        public SMSEbola SMSEngineL2W2Expand(SMSEbola pSMS, bool pIsStepping = false) {
            IEnumerable<SMSStage2Model> _l2List = null;

            if (pSMS.l2List != null) {
                _l2List = pSMS.l2List;
            }
            else {
                _l2List = TemplateLv2Lst.Where(k => (k.TemplateTypeEnum == pSMS.TemplateType || k.TemplateTypeEnum == TemplateType.GLOBAL) && (k.wLang == pSMS.Lang || k.wLang == "GLOBAL") && k.wRecipientType == pSMS.RecipientType);
                pSMS.l2List = _l2List;
            }

            var _l2ObjList = pSMS.L2ObjectList;
            var _i = 0;
            L2Object _curL2 = null;
            List<L2Object> _listL2Temp = null;
            SMSStage2Model _l2 = null;
            bool _preConditionResult = true;
            bool _ifConditionResult = true;

            int _tryCnt = 0;

            do {
                while (_i < _l2ObjList.Count) {
                    _curL2 = _l2ObjList[_i];

                    if (_curL2.L2ObjectType == TType.w2PlaceHolderType) {
                        _l2 = _l2List.FirstOrDefault(r => r.wTemplateName == L2Object.UnTemplateName(_curL2.TemplateSection));
                        if (_l2 != null) {
                            _preConditionResult = EvaluateBoolean(pSMS.Data, _l2.wPreCondition, FuncDict);

                            if (_preConditionResult) {
                                _ifConditionResult = EvaluateBoolean(pSMS.Data, _l2.wIfCondition, FuncDict);
                                _listL2Temp = StringTemplateToL2Object(_ifConditionResult ? (_l2.wIfTrueTemplateValue ?? "") : (_l2.wIfFalseTemplateValue ?? ""), pSMS.TemplateType, pSMS.Lang, pSMS.Data);
                                if (_listL2Temp.Count >= 1) {
                                    _l2ObjList.RemoveAt(_i);
                                    _l2ObjList.InsertRange(_i, _listL2Temp);
                                    if (pIsStepping)
                                        break;
                                }
                                if (_ifConditionResult) {
                                    if (!string.IsNullOrWhiteSpace(_l2.IfTrueTemplateFunctionCall)) {
                                        EvaluateAction(pSMS.Data, TransformFC(_l2.IfTrueTemplateFunctionCall), FuncDict);
                                    }
                                }
                                else {
                                    if (!string.IsNullOrWhiteSpace(_l2.IfFalseTemplateFunctionCall)) {
                                        EvaluateAction(pSMS.Data, TransformFC(_l2.IfFalseTemplateFunctionCall), FuncDict);
                                    }
                                }
                                if (!string.IsNullOrWhiteSpace(_l2.FinalTemplateFunctionCall)) {
                                    EvaluateAction(pSMS.Data, TransformFC(_l2.FinalTemplateFunctionCall), FuncDict);
                                }
                            }
                            else {
                                _curL2.SetL2ObjectType(TType.wL2Finished);
                                _curL2.Value = "";
                            }
                        }
                    }
                    _i++;
                }
                pSMS.L2ObjectList = _l2ObjList;
                _tryCnt++;
            } while ((!pIsStepping && pSMS.IsW2TagPresent && _tryCnt < 99)); //if not stepping, loop until no w2 tags; if stepping, do only one pass

            pSMS.DebugStageListAdd(new DebugStage() {
                Stage = 2,
                Operation = "L2W2Expand",
                Content = string.Join("", pSMS.L2ObjectList.Select(r => r.Value ?? r.TemplateSection))
            });

            return pSMS;
        }

        public SMSEbola SmsEngineL2Calc(SMSEbola pSMS, bool pIsStepping = false) {
            IEnumerable<SMSStage2Model> _l2List = null;

            if (pSMS.l2List != null) {
                _l2List = pSMS.l2List;
            }
            else {
                _l2List = TemplateLv2Lst.Where(k => (k.TemplateTypeEnum == pSMS.TemplateType || k.TemplateTypeEnum == TemplateType.GLOBAL) && (k.wLang == pSMS.Lang || k.wLang == "GLOBAL") && k.wRecipientType == pSMS.RecipientType);
                pSMS.l2List = _l2List;
            }

            var _l2ObjList = pSMS.L2ObjectList;
            var _i = 0;
            L2Object _curL2 = null;

            int _tryCnt = 0;

            do {
                while (_i < _l2ObjList.Count) {
                    _curL2 = _l2ObjList[_i];

                    if (_curL2.L2ObjectType == TType.wDataType) {
                        _curL2.L2Calc(_l2List);
                    }
                    _i++;
                }
                pSMS.L2ObjectList = _l2ObjList;
                _tryCnt++;
            } while ((!pIsStepping && pSMS.IsDataTagPresent && _tryCnt < 99)); //if not stepping, loop until no w2 tags; if stepping, do only one pass

            if (_tryCnt > 90) {
                throw new Exception("Loop reference occured, please double check your sms template: \r\n" + JsonConvert.SerializeObject(pSMS.L2ObjectList.Where(r => r.L2ObjectType == TType.w2PlaceHolderType).ToList()));
            }

            pSMS.DebugStageListAdd(new DebugStage() {
                Stage = 2,
                Operation = "L2Calc",
                Content = string.Join("", pSMS.L2ObjectList.Select(r => {
                    var _result = "";
                    if (r.Value == null && r.L2ObjectType == TType.wL2CalcFinished) {
                        _result = "~NULL~";
                    }
                    else if (r.L2ObjectType == TType.wL2CalcFinished) {
                        _result = r.Value.ToString(); //TODO: the value may not have to string method if not primitive types
                    }
                    else if (r.L2ObjectType == TType.wL2Finished) {
                        _result = r.TemplateSection;
                    }
                    return _result;
                }))
            });

            return pSMS;
        }

        #endregion SmsEngineL2

        #region SmsEngineL3

        public SMSEbola SMSEngineL3(SMSEbola pSMS, bool pIsStepping = false) {
            do {
                pSMS = SmsEngineL3Format(pSMS);
            } while (pSMS.IsL2FinishedPresent && !pIsStepping);
            return pSMS;
        }

        public SMSEbola SmsEngineL3Format(SMSEbola pSMS, bool pIsStepping = false) {
            IEnumerable<SMSStage2Model> _l2List = null;

            if (pSMS.l2List != null) {
                _l2List = pSMS.l2List;
            }
            else {
                _l2List = TemplateLv2Lst.Where(k => (k.TemplateTypeEnum == pSMS.TemplateType || k.TemplateTypeEnum == TemplateType.GLOBAL) && (k.wLang == pSMS.Lang || k.wLang == "GLOBAL") && k.wRecipientType == pSMS.RecipientType);
                pSMS.l2List = _l2List;
            }

            if (_l2List.Count() == 0) {
                throw new ArgumentNullException("Missing TemplateLex2Db where TemplateType:" + pSMS.TemplateType + ", Lang" + pSMS.Lang);
            }
            pSMS.l2List = _l2List;

            var _l2ObjList = pSMS.L2ObjectList;
            var _i = 0;
            L2Object _curL2 = null;

            do {
                while (_i < _l2ObjList.Count) {
                    _curL2 = _l2ObjList[_i];
                    _curL2.Value = _curL2.L3Format(_l2List, TemplateLv3Lst);
                    _i++;
                }
            } while ((!pIsStepping && _i < _l2ObjList.Count)); //if not stepping, loop until no L2Finished tags; if stepping, do only one pass
            pSMS.L2ObjectList = _l2ObjList;

            string _lv3Content = string.Join("", pSMS.L2ObjectList.Select(r => r.Value ?? r.TemplateSection));

            foreach (SMSStage3Model _lv3Info in TemplateLv3Lst) {
                if (_lv3Info.wLang == pSMS.Lang && _lv3Info.wTemplateType == pSMS.TemplateType.ToString() && _lv3Info.wRecipientType == pSMS.RecipientType) {
                    _lv3Content = _lv3Content.Replace("<w" + _lv3Info.wTemplateName + ">", _lv3Info.wValue);
                }
            }

            pSMS.DebugStageListAdd(new DebugStage() {
                Stage = 3,
                Operation = "Format",
                Content = _lv3Content
            });

            return pSMS;
        }

        #endregion SmsEngineL3

        #region SmsEngineL4

        public SMSEbola SmsEngineL4(SMSEbola pSMS, bool pIsStepping = false) {
            string _result = "";
            _result = string.Concat(pSMS.L2ObjectList.Select(r => r.Value));
            _result = _result.Replace("\\r\\n", Environment.NewLine);
            pSMS.SetL4SmsResult(_result);

            foreach (SMSStage3Model _lv3Info in TemplateLv3Lst) {
                if (_lv3Info.wLang == pSMS.Lang) {
                    _result = _result.Replace("<w" + _lv3Info.wTemplateName + ">", _lv3Info.wValue);
                }
            }

            if (pSMS.Lang == "zh-CN") {
                _result = ChineseConverter.Convert(_result, ChineseConversionDirection.TraditionalToSimplified);
            }

            pSMS.DebugStageListAdd(new DebugStage() {
                Stage = 4,
                Operation = "Concat",
                Content = _result,
            });

            return pSMS;
        }

        #endregion SmsEngineL4
    }
}