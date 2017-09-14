using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {
    public partial class GetIOUTran_Base_PrintDataResult {
        [DataMember]
        public string wTitleContractNo {
            get {
                string _wTitleContractNo = "";
                if (wIOUType == "IOU") {
                    _wTitleContractNo = (String.IsNullOrEmpty(wIOUContractNo) == true) ? "" : Lang.txtContractNo + " : " + wIOUContractNo;
                } else if (wIOUType == "CH" && wIsEnablePrintContractNo == "Y") {
                    _wTitleContractNo = (String.IsNullOrEmpty(wCashIOUContractNo) == true) ? "" : Lang.txtCashIOUContractNo + " : " + wCashIOUContractNo;
                } else {
                    _wTitleContractNo = "";
                }

                if (wSunCityline != "Y") {
                    _wTitleContractNo = "";
                }

                return _wTitleContractNo;
            }
            set { }
        }

        [DataMember]
        public string wTitleRefNo {
            get {
                string _wTitleRefNo = "";
                if (wIOUType == "IOU") {
                    _wTitleRefNo = (String.IsNullOrEmpty(wIOUContractNo) == true) ? "" : Lang.txtIOURefNo + " :";
                } else if (wIOUType == "CH" && wIsEnablePrintContractNo == "Y") {
                    _wTitleRefNo = (String.IsNullOrEmpty(wCashIOUContractNo) == true) ? "" : Lang.txtIOURefNo + " :";
                }

                if (wSunCityline != "Y") {
                    _wTitleRefNo = (String.IsNullOrEmpty(wCashIOUContractNo) == true) ? "" : Lang.txtIOURefNo + " :";
                }
                return _wTitleRefNo;
            }
            set { }
        }

        //private string _wRmkIOUOutStanding;
        [DataMember]
        public string wRmkIOUOutStanding {
            get {
                if (wTranType == "CIR" || wTranType == "IR" || wTranType == "SR") {
                    String _wAmount = "";
                    Amount10kConvertor __Convertor = new Amount10kConvertor();
                    StatusToStrConverter _IOconverter = new StatusToStrConverter();
                    //IOUReturnTypeOptLst _converterParam = new IOUReturnTypeOptLst();
                    if (wOriginalAmount != 0) {
                        _wAmount = Lang.Amount + " " +
                        __Convertor.Convert(Math.Round((decimal)wOriginalAmount, 0), null, null, null).ToString() +
                        Lang.tenk + ",";
                    }

                    String _penaltyRtnAmt = "";
                    if (wPenaltyRtnAmount != 0) {
                        _penaltyRtnAmt = Lang.txtPenaltyRtnAmount + " " +
                            __Convertor.Convert(Math.Round((decimal)wPenaltyRtnAmount, 0), null, null, null).ToString() +
                            Lang.tenk + ",";
                    }
                    if (_wAmount != "" && _penaltyRtnAmt != "")
                        _penaltyRtnAmt = _penaltyRtnAmt + "\n";

                    string _wRmkIOUOutStanding = Lang.txtOutStandingPartPrint + " " +
                        _IOconverter.Convert(wReturnType, null, IOUReturnTypeOptLst.Options, null).ToString() + " " +
                        _wAmount +
                        _penaltyRtnAmt +
                        Lang.txtOutStandingPrint +
                        Lang.Amount + " " +
                        __Convertor.Convert(Math.Round((decimal)wOutStanding, 0), null, null, null).ToString() +
                        Lang.tenk;

                    return _wRmkIOUOutStanding;
                } else {
                    return "";
                }
            }
            set { }
        }

        [DataMember]
        public decimal wTotPenaltyRtn {
            get {
                return wPenaltyRtnAmount ?? 0;
            }
            set { }
        }
        [DataMember]
        public string wTxtPenaltyM {
            get {
                if (wIOUType == "IOU") {
                    return Lang.txtPenaltyM;
                } else {
                    return "";
                }
            }
            set { }
        }
        [DataMember]
        public string wChipTranTranTypeCR {
            get {
                return Lang.ChipTranTranTypeCR;

            }
            set { }
        }
        [DataMember]
        public string wTxtRemark {
            get {
                return String.Format("{0}: {1}", Lang.wRemark, wBorrower);
            }
            set { }
        }
        [DataMember]
        public string wTxtReturnType {
            get {
                return IOUReturnTypeOptLst.Options.Where(x => x.Key == wReturnType).Select(x => x.Title).FirstOrDefault();
            }
            set { }
        }
        [DataMember]
        public string wtxtAmount_Kor {
            get {

                AmountWordConvertor _amtconverter = new AmountWordConvertor();

                string _rtn = "";

                _rtn = _rtn + "( ";

                _rtn = _rtn + wCurrCode + " " + (wAmount ?? 0).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT) + " ";

                _rtn = _rtn + wCurrCodeCName + " " + _amtconverter.Convert(wAmount, null, null, null).ToString() + " ";

                _rtn = _rtn + ")";

                return _rtn;
            }
            set { }
        }
    }
}
