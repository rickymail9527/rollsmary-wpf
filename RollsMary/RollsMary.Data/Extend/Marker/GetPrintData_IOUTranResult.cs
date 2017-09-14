using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.MarkerContext {
    public partial class GetPrintData_IOUTranResult {
        [DataMember]
        public string wTitleContractNo {
            get {
                string _wTitleContractNo = "";
                if (wIOUType == "IOU") {
                    _wTitleContractNo = (String.IsNullOrEmpty(wIOUContractNo) == true) ? "" : Lang.txtContractNo + " : " + wIOUContractNo;
                }
                else if (wIOUType == "CH" && wIsEnablePrintContractNo == "Y") {
                    _wTitleContractNo = (String.IsNullOrEmpty(wCashIOUContractNo) == true) ? "" : Lang.txtCashIOUContractNo + " : " + wCashIOUContractNo;
                }
                else {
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
                }
                else if (wIOUType == "CH" && wIsEnablePrintContractNo == "Y") {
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
                    if (wAmount != 0) {
                        _wAmount = Lang.Amount + " " +
                        __Convertor.Convert(Math.Round((decimal)wOriginalAmount, 0), null, null, null).ToString() +
                        Lang.tenk + ",";
                    }

                    String _penaltyRtnAmt = "";
                    if (wPenaltyRtnAmountHKD != 0) {
                        _penaltyRtnAmt = Lang.txtPenaltyRtnAmount + " " +
                            __Convertor.Convert(Math.Round((decimal)wPenaltyRtnAmountHKD, 0), null, null, null).ToString() +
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
                }
                else {
                    return "";
                }
            }
            set { }
        }
    }
}
