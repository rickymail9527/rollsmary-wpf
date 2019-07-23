using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model.Messages;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model.Messages;
using RollsMary.Marker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Marker.ViewModel.Popup {
    /// <summary>
    /// Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
    /// </summary>
    public class PrintPreviewMarker_AustViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewMarker_AustMessage> {
        public bool IsIOURefNo_AutoGen = false;
        public string __isEnableContractNo = "";
        public string __isEnablePrintContractNo = "";
        private string _tel = "";
        private DateTimeToLocalConverter __convertor = new DateTimeToLocalConverter();
        private IMarkerRepository _repository;
        public PrintPreviewMarker_AustViewModel(IMarkerRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIEWMARKER_AUST;
            //ModuleTitle = "Print Preview Marker_aust";
            //@@ModuleTitle = Lang.PrintPreview;

            base.TitleName = Lang.PrintPreview;

            base.Set_ViewModel();
        }

        #region getter and setter
        public string wRefNo { get; set; }
        public string wTitleContractNo { get; set; }
        public string wCustCName { get; set; }
        public string wCustIDNo { get; set; }
        public string wAgentCode { get; set; }
        public string wAgentCName { get; set; }
        public string wAgentAddress { get; set; }
        public string wAgentTelZip { get; set; }
        public string wAgentTel { get; set; }
        public string wRemark { get; set; }
        public string wRmkIOUOutStanding { get; set; }
        public string wAmt { get; set; }
        public string wCwAmt { get; set; }
        public string wCurrentOutDate { get; set; }

        #endregion

        #region functions
        private void DataBind() {
            RaisePropertyChanged("wwRefNo");
            RaisePropertyChanged("wTitleContractNo");
            RaisePropertyChanged("wCustCName");
            RaisePropertyChanged("wCustIDNo");
            RaisePropertyChanged("wAgentCode");
            RaisePropertyChanged("wAgentCName");
            RaisePropertyChanged("wAgentAddress");
            RaisePropertyChanged("wAgentTelZip");
            RaisePropertyChanged("wAgentTel");
            RaisePropertyChanged("wRemark");
            RaisePropertyChanged("wRmkIOUOutStanding");
            RaisePropertyChanged("wAmt");
            RaisePropertyChanged("wCwAmt");
            RaisePropertyChanged("wCurrentOutDate");
        }

        protected override async void LoadData() {

            var _rt = new GetIOUTran_RptAustRt(){
                RowID = _printObj.RowID
            };
            var _rp = await _repository.GetIOUTran_RptAust(_rt);
            Amount10kConvertor __Convertor = new Amount10kConvertor();
            AmountWordConvertor __WordConvertor = new AmountWordConvertor();
            RollsMary.Share.Helper.ValueToLabel.StatusToStr _IOconverter = new RollsMary.Share.Helper.ValueToLabel.StatusToStr();
            IOUReturnTypeOptLst _converterParam = new IOUReturnTypeOptLst();
            if (_rp.m_result != null) {
                if (_printObj.wIOUType == "IOU") {
                    this.wTitleContractNo = (String.IsNullOrEmpty(_printObj.wIOUContractNo) == true) ? "" : Lang.txtContractNo + " : " + _printObj.wIOUContractNo;
                }
                else if (_printObj.wIOUType == "CH" && __isEnablePrintContractNo == "Y") {
                    this.wTitleContractNo = (String.IsNullOrEmpty(_printObj.wCashIOUContractNo) == true) ? "" : Lang.txtCashIOUContractNo + " : " + _printObj.wCashIOUContractNo;
                }
                else
                    wTitleContractNo = string.Empty;

                var _result = _rp.m_result;
                wAmt = Math.Round((decimal)_result.wAmount).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                wCwAmt = __WordConvertor.Convert(Math.Round((decimal)_result.wAmount, 0), null, null, null).ToString();

                if (_printObj.wTranType == "CIR" || _printObj.wTranType == "IR" || _printObj.wTranType == "SR") {
                    string _wAmount = "";
                    if (_printObj.wAmount != 0) {
                        _wAmount = Lang.Amount + " " +
                        __Convertor.Convert(Math.Round((decimal)_printObj.wAmount, 0), null, null, null).ToString() +
                        Lang.tenk + ",";
                    }

                    string _penaltyRtnAmt = "";
                    if (_printObj.wPenaltyRtnAmountHKD != 0) {
                        _penaltyRtnAmt = Lang.txtPenaltyRtnAmount + " " +
                        __Convertor.Convert(Math.Round((decimal)_printObj.wPenaltyRtnAmount, 0), null, null, null).ToString() +
                        Lang.tenk + ",";
                    }
                    if (_wAmount != "" && _penaltyRtnAmt != "")
                        _penaltyRtnAmt = _penaltyRtnAmt + "\n";

                    string _outStanding = "0";
                    if (_result.wOutstanding != 0) {
                        _outStanding = Math.Round((decimal)_result.wOutstanding, 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                    }

                    string _returnType = _printObj.wReturnType;
                    string _rmk = Lang.txtOutStandingPartPrint + " " +
                        _IOconverter.Convert(_returnType, _converterParam.GetType(), _converterParam, null).ToString() + " " +

                        _wAmount +
                        _penaltyRtnAmt +

                        Lang.txtOutStandingPrint +
                        Lang.Amount + " " +
                        __Convertor.Convert(Math.Round((decimal)_result.wOutstanding, 0), null, null, null).ToString() +
                        Lang.tenk;

                    wRmkIOUOutStanding = _rmk;
                    wAmt = _outStanding;
                    wCwAmt = __WordConvertor.Convert(Math.Round((decimal)_result.wOutstanding, 0), null, null, null).ToString();
                }

                wRefNo = _result.wRefNo;
                wCustCName = _result.wCustCName;
                wCustIDNo = _result.wCustIDNo;
                wAgentCode = _result.wAgentCode;
                wAgentCName = _result.wAgentCName;
                wAgentAddress = _result.wAgentAddress;
                wAgentTelZip = _result.wAgentZip;
                wAgentTel = _result.wAgentTel;
                wRemark = _printObj.wRemark;
                wCurrentOutDate = ((DateTime)__convertor.Convert(_result.wCurDateTime, null, null, null)).ToString(ConstantString.STR_DATEMINUTE);
            }
            DataBind();
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewMarker_Aust",
                Top = 10,
                wCompGroupID = LoginInfo.wCompGroupID ?? string.Empty,
                wCompNo = LoginInfo.wCompNo,
                wConverter = string.Empty,
                wConverterParam = string.Empty,
                wFieldName = field,
                wHeight = null,
                wIsHeader = null,
                wLineGrp = string.Empty,
                wStringFormat = string.Empty,
                wWidth = null,
                key = field
            };

            return item;
        }

        protected override void InitEleStyleDefault() {
            base.InitEleStyleDefault();
            var _dic = new Dictionary<string, PrintoutAlignTypesRt>();
            _dic.Add("wRefNo", GetField("wRefNo", 18));
            _dic.Add("wTitleContractNo", GetField("wTitleContractNo", 15));
            _dic.Add("wCustCName", GetField("wCustCName", 18));
            _dic.Add("wCustIDNo", GetField("wCustIDNo", 18));
            _dic.Add("wAgentCode", GetField("wAgentCode", 18));
            _dic.Add("wAgentCName", GetField("wAgentCName", 18));
            _dic.Add("wAgentAddress", GetField("wAgentAddress", 18));
            _dic.Add("wAgentTelZip", GetField("wAgentTelZip", 18));
            _dic.Add("wAgentTel", GetField("wAgentTel", 18));
            _dic.Add("wRemark", GetField("wRemark", 18));
            _dic.Add("wRmkIOUOutStanding", GetField("wRmkIOUOutStanding", 18));
            _dic.Add("wAmt", GetField("wAmt", 18));
            _dic.Add("wCwAmt", GetField("wCwAmt", 18));
            _dic.Add("wCurrentOutDate", GetField("wCurrentOutDate", 18));
            EleStyle = _dic;
        }
        #endregion 
    }
}
