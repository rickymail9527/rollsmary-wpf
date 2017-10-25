using System;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class LogDescConverter : IValueConverter {
        //Lang    
        private const string __langPattern = @"<_[\w]{3,30}_>";
        //日期 2016-01-12T16:21:46 去掉T                                                         
        private const string __dateTimePattern = @"[\d]{4}-[\d]{1,2}-[\d]{1,2}T[\d]{1,2}:[\d]{1,2}:[\d]{1,2}[.]{0,1}[\d]{0,7}";
        private const string _PredDatePattern = @"[\d]{4}-[\d]{1,2}-[\d]{1,2}";
        private const string _timePattern = @"[\d]{2}:[\d]{2}:[\d]{2}";
        //用Converter轉 e.g. <_wSex_ Converter='StatusConverter'>F</_wSex_>=><_wSex_ Converter='_StatusConverter'>M</_wSex_> 轉為 性別：女=>男  
        private const string __converterPatter = @"<_[\w]{3,50}_ Converter='[_]{0,1}[\w]{3,50}'>[\w]{0,20}</_[\w]{3,50}_>";
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            try {
                if (value is string) {
                    string _logDesc = value.ToString();
                    //Lang
                    MatchCollection _mc = Regex.Matches(_logDesc, __langPattern);
                    string _subString = "";
                    string _ReturnLogDesc = _logDesc;
                    foreach (Match _langKey in _mc) {
                        //Title 用Langue顯示，
                        //e.g. 將<_wAgentName_> 轉為 代理名稱,注：現在先用Lang找wAgentName，如果沒有的話再重新找txtAgentName
                        _subString = _langKey.Value.Substring(2, _langKey.Value.LastIndexOf('_') - 2);
                        _ReturnLogDesc = _ReturnLogDesc.Replace(_langKey.Value, Share.Utils.GetLangBySimilarKey(_subString));
                    }

                    //用Converter轉
                    //e.g. <_wSex_ Converter='StatusConverter'>F</_wSex_>=><_wSex_ Converter='_StatusConverter'>M</_wSex_> 轉為 性別：女=>男           
                    MatchCollection _mcConv = Regex.Matches(_logDesc, __converterPatter);

                    string _subKey = "";
                    string _subValue = "";
                    string _subLang = "";
                    string _converCName = "";
                    foreach (Match _convKey in _mcConv) {
                        _subKey = _convKey.Value.Substring(2, _convKey.Value.IndexOf("_ Converter") - 2);//先取Key
                        _subValue = _convKey.Value.Substring(_convKey.Value.IndexOf('>') + 1, _convKey.Value.LastIndexOf('<') - _convKey.Value.IndexOf('>') - 1);
                        _subLang = Share.Utils.GetLangByKey(_subKey.Substring(_subKey.IndexOf('_') + 1));

                        //Get Sub converter Name
                        _converCName = GetSubConvValue(_subKey, _subValue);
                        if (_convKey.Value.Contains("_ Converter='_")) {
                            _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, _converCName);
                        } else {
                            _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, _subLang + ": " + _converCName);
                        }

                    }
                    //end Converter


                    //轉日期             
                    MatchCollection _mcDateConv = Regex.Matches(_ReturnLogDesc, __dateTimePattern);
                    Regex _preDateRegexConv = new Regex(_PredDatePattern);
                    Regex _timePatternConv = new Regex(_timePattern);
                    foreach (Match _convKey in _mcDateConv) {
                        // = Date + Time
                        string _dateTimeStr = _preDateRegexConv.Match(_convKey.Value).Value + " " + _timePatternConv.Match(_convKey.Value).Value;
                        _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, _dateTimeStr);

                    }

                    return _ReturnLogDesc;
                } else {
                    return value;
                }
            } catch { }
            return value;
        }

        /// <summary>
        /// Get Sub Converter Name
        /// </summary>
        /// <returns></returns>
        private string GetSubConvValue(string pSubKey, string pSubValue) {
            string _converCName = "";
            try {
                switch (pSubKey) {
                    //mAgent                            
                    case "mAgent_wSex":
                    case "wSex":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.SexOptLst.Options, null))).Title;
                        break;
                    case "wIDType":
                    case "mAgent_wIDType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IDTypeOptionLst.Options, null))).Title;
                        break;
                    case "mAgent_wAuStore":
                    case "wAuStore":
                    case "mAgent_wAuIOU":
                    case "wAuIOU":
                    case "mAgent_wAuRoom":
                    case "wAuRoom":
                    case "mAgent_wAuTicket":
                    case "wAuTicket":
                    case "mAgent_wAuExp":
                    case "wAuExp":
                    case "mAgent_wAuOther":
                    case "wAuOther":
                    case "mAgent_wStoreLock":
                    case "wStoreLock":
                    case "mAgent_wStoreNegative":
                    case "wStoreNegative":
                    case "mAgent_wStoreNoInt":
                    case "wStoreNoInt":
                    //mAgentExt begin
                    case "wStopM":
                    case "wStopSettleTran":
                    case "wCreditBlackList":
                    case "wStopExp":
                    case "wExpAutoPay":
                        //mAgentExt end
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.DoubleIdentityOptLst.Options, null))).Title;
                        break;
                    case "wAccountType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.AgentAccountTypeLst.Options, null))).Title;
                        break;
                    case "mAgent_wStatus":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.AgentStatusLst.Options, null))).Title;
                        break;
                    case "mAgent_wType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.AgentTypeOptLst.Options, null))).Title;
                        break;

                    //mAgentExt
                    case "wMarketLevelType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.MarketLevelTypeOptLst.Options, null))).Title;
                        break;

                    //mAgentRemarkHis
                    case "mAgentRemarkHis_wImportance":
                    case "wImportance":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.RemarkImportanceLst.Options, null))).Title;
                        break;

                    //mCustomer --舊版的Process_TranLog裡面沒有，先忽略
                    //case "CONV_mCustomer_wSex":
                    //    _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, ((Share.Models.Option)(new StatusConverter().Convert(_subValue, null, Share.Global.OptionLst.SexOptLst.Options, null))).Title);
                    //    break; 
                    //case "CONV_mCustomer_wStatus":
                    //    _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, ((Share.Models.Option)(new StatusConverter().Convert(_subValue, null, Share.Global.OptionLst.ActiveStatusLst.Options, null))).Title);
                    //    break;
                    //case "CONV_mCustomer_wIDType":
                    //    _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, ((Share.Models.Option)(new StatusConverter().Convert(_subValue, null, Share.Global.OptionLst.IDTypeOptionLst.Options, null))).Title);
                    //    break;
                    //case "CONV_mCustomer_wType":
                    //    _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, ((Share.Models.Option)(new StatusConverter().Convert(_subValue, null, Share.Global.OptionLst.CustomerTypeLst.Options, null))).Title);
                    //    break;
                    //case "CONV_mCustomer_wIsTelbet":
                    //    _ReturnLogDesc = _ReturnLogDesc.Replace(_convKey.Value, ((Share.Models.Option)(new StatusConverter().Convert(_subValue, null, Share.Global.OptionLst.CheckBoxValLst.Options, null))).Title);
                    //    break;

                    //eBFTran --舊版的Process_TranLog裡面沒有，先忽略
                    //case "CONV_eBFTran_wShift":
                    //    break;
                    //case "CONV_eBFTran_wActionType":
                    //    break;
                    //case "CONV_eBFTran_wItemGrp":
                    //    break;

                    //eCapitalTran --這個沒有

                    //eChipTran
                    case "eChipTran_wStoreType":
                    case "wStoreType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.ChipStoreTypeLst.Options_ALL, null))).Title;
                        break;

                    //eExpTran --這個沒有

                    //eIOUPenalty ActionTypeOptLst
                    case "eIOUPenalty_wActionType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.ActionTypeOptLst.Options, null))).Title;
                        break;

                    //eIOUTran
                    case "eIOUTran_wTranType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IOUTranTypeLst.Options_IOU_O, null))).Title;
                        break;
                    case "wIOUType":
                    case "eIOUTran_wIOUType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IOUTypeLst.Options, null))).Title;
                        break;
                    case "wConditionType":
                    case "eIOUTran_wConditionType":

                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IOUTranConditionTypeOptLst.Options, null))).Title;
                        break;
                    case "eIOUTran_wReturnType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IOUReturnTypeOptLst.Options, null))).Title;
                        break;
                    case "wRateType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.RateTypeOptLst.Options, null))).Title;
                        break;

                    //eSpecialIOUTran
                    case "eSpecialIOUTran_wTranType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IOUTranTypeLst.Options_All, null))).Title;
                        break;
                    case "eSpecialIOUTran_wIOUType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IOUTypeLst.Options, null))).Title;
                        break;
                    case "eSpecialIOUTran_wConditionType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.IOUTranConditionTypeOptLst.Options, null))).Title;
                        break;
                    case "eSpecialIOUTran_wReturnType":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.SpIOUReturnTypeOptLst.Options, null))).Title;
                        break;

                    case "wStatusPlace":
                    //eOpetateTranDtl
                    case "eOperateTranDtl_wStatusPlace":

                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.PlaceStatusLst.Options, null))).Title;
                        break;
                    case "eOperateTranDtl_wStatusOperate":
                    case "wStatusOperate":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.BPlay.BPlayStatusLst.Options, null))).Title;
                        break;
                    case "eOperateTranDtl_wStatusSMS":
                    case "wStatusSMS":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.BPlay.BPlaySMSTypeLst.Options, null))).Title;
                        break;

                    //eForeignTranDtl
                    case "eForeignTranDtl_wStatusPlace":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.PlaceStatusLst.Options, null))).Title;
                        break;
                    case "eForeignTranDtl_wStatusSMS":
                        _converCName = ((Share.Models.Option)(new StatusConverter().Convert(pSubValue, null, Share.Global.OptionLst.BPlay.BPlaySMSTypeLst.Options, null))).Title;
                        break;
                    default:
                        _converCName = "";
                        break;

                }

            } catch { _converCName = pSubValue; }

            return _converCName;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            if (value is string && parameter != null) return parameter;
            return value;
        }
    }
}
