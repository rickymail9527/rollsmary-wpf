using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
namespace RollsMary.Marker.ViewModel.Popup {
    /// <summary>
    /// Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
    /// </summary>
    public class PrintPreviewMarkerViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewMarkerMessage> {
        private bool IsIOURefNo_AutoGen = false;
        private string __isEnableContractNo = "";
        private string __isEnablePrintContractNo = "";
        private string __sunCityline;
        private string _returnType;
        private IMarkerRepository _repository;
        public PrintPreviewMarkerViewModel(IMarkerRepository pRepository) {
            PrintAreaHeight = 680 * 0.58;

            _repository = pRepository;
            VisRefNo = Visibility.Collapsed;
            //VisIOUContractNo = Visibility.Collapsed;
            //VisCashIOUContractNo = 
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIEWMARKER;
            //ModuleTitle = "Print Preview Marker";
            //@@ModuleTitle = Lang.PrintPreview;

            base.TitleName = Lang.PrintPreview;
            IsBusy = true;
            base.Set_ViewModel();
        }

        #region getter and setter

        private double _printAreaWidth;
        public double PrintAreaWidth {
            get { return _printAreaWidth; }
            set { Set(() => PrintAreaWidth, ref _printAreaWidth, value); }
        }

        private double _printAreaHeight;
        public double PrintAreaHeight {
            get { return _printAreaHeight; }
            set {
                Set(() => PrintAreaHeight, ref _printAreaHeight, value);
            }
        }

        private Visibility _visRefNo;
        public Visibility VisRefNo {
            get { return _visRefNo; }
            set { Set(() => VisRefNo, ref _visRefNo, value); }
        }

        private string _titleContractNo;
        public string TitleContractNo {
            get { return _titleContractNo; }
            set {
                Set(() => TitleContractNo, ref _titleContractNo, value);
            }
        }

        private string _titleRefNo;
        public string TitleRefNo {
            get { return _titleRefNo; }
            set { Set(() => TitleRefNo, ref _titleRefNo, value); }
        }

        private Visibility _visTitleContractNo;
        public Visibility VisTitleContractNo {
            get { return _visTitleContractNo; }
            set { Set(() => VisTitleContractNo, ref _visTitleContractNo, value); }
        }

        private Visibility _visSpContractNo;
        public Visibility VisSpContractNo {
            get { return _visSpContractNo; }
            set { Set(() => VisSpContractNo, ref _visSpContractNo, value); }
        }

        private string _wAmount;
        public string wAmount {
            get { return _wAmount; }
            set {
                Set(() => wAmount, ref _wAmount, value);
            }
        }

        private decimal _wCAmount;
        public decimal wCAmount {
            get { return _wCAmount; }
            set { Set(() => wCAmount, ref _wCAmount, value); }
        }

        private string _borrower;
        public string Borrower {
            get { return _borrower; }
            set { Set(() => Borrower, ref _borrower, value); }
        }

        private Visibility _visRmkIOUOutStanding;
        public Visibility VisRmkIOUOutStanding {
            get { return _visRmkIOUOutStanding; }
            set { Set(() => VisRmkIOUOutStanding, ref _visRmkIOUOutStanding, value); }
        }

        private string _RmkIOUOutStanding;
        public string RmkIOUOutStanding {
            get { return _RmkIOUOutStanding; }
            set {
                Set(()=>RmkIOUOutStanding, ref _RmkIOUOutStanding, value);
            }
        }

        private GetAgentByCodeInResult _CurrentItem;
        public GetAgentByCodeInResult CurrentItem {
            get { return _CurrentItem; }
            set { Set(() => CurrentItem, ref _CurrentItem, value); }
        }

        #endregion

        #region private functions

        protected override async void LoadData() {
            LoadAgent();
            wAmount = _printObj.wAmount.ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            AmountWordConvertor __WordConvertor = new AmountWordConvertor();
            wCAmount = _printObj.wAmount;// __WordConvertor.Convert(Math.Round(_printObj.wAmount, 0), null, null, null).ToString();

            VisRefNo = IsIOURefNo_AutoGen ? Visibility.Visible : Visibility.Collapsed;
            _returnType = _printObj.wReturnType;
            __sunCityline = string.IsNullOrEmpty(LoginInfo.wExtLineGrp) ? "N" : (LoginInfo.wExtLineGrp.Contains('|' + _printObj.wLineGrp + '|') ? "N" : "Y");
            if (_printObj.wIOUType == "IOU") {
                TitleContractNo = (String.IsNullOrEmpty(_printObj.wIOUContractNo) == true) ? "" : Lang.txtContractNo + " : " + _printObj.wIOUContractNo;
                TitleRefNo = (String.IsNullOrEmpty(_printObj.wIOUContractNo) == true) ? "" : Lang.txtIOURefNo + " :";
            }
            else if (_printObj.wIOUType == "CH" && __isEnablePrintContractNo == "Y") {
                TitleContractNo = (String.IsNullOrEmpty(_printObj.wCashIOUContractNo) == true) ? "" : Lang.txtCashIOUContractNo + " : " + _printObj.wCashIOUContractNo;
                TitleRefNo = (String.IsNullOrEmpty(_printObj.wCashIOUContractNo) == true) ? "" : Lang.txtIOURefNo + " :";
            }
            else
                VisTitleContractNo = Visibility.Collapsed;

            if (__sunCityline == "Y") {
                VisSpContractNo = Visibility.Visible;
                VisRefNo = Visibility.Visible;
            }
            else {
                VisSpContractNo = Visibility.Collapsed;
                TitleRefNo = (String.IsNullOrEmpty(_printObj.wCashIOUContractNo) == true) ? "" : Lang.txtIOURefNo + " :";
            }

            if (_printObj.wTranType == "CIR" || _printObj.wTranType == "IR" || _printObj.wTranType == "SR") {
                wAmount = "";
                wCAmount = 0;

                //__wcf.GetVwIOUTranByRowIDOutStanding(_printObj.RowID, _printObj.wRefNo).Completed += IOUOutStanding_Completed;
                var pRt = new GetVwIOUTran_ByRowIDOutStandingRt(){
                    pRefNo = _printObj.wRefNo,
                    pRowID = _printObj.DataRowID
                };
                var rp = await _repository.GetVwIOUTran_ByRowIDOutStanding(pRt);

                decimal _outStanding = rp.wResult;

                Amount10kConvertor __Convertor = new Amount10kConvertor();
                
                var _IOconverter = new RollsMary.Share.Helper.ValueToLabel.StatusToStr();
                IOUReturnTypeOptLst _converterParam = new IOUReturnTypeOptLst();

                String _wAmount = "";
                if (_printObj.wAmount != 0) {
                    _wAmount = Lang.Amount + " " +
                    __Convertor.Convert(Math.Round((decimal)_printObj.wAmount, 0), null, null, null).ToString() +
                    Lang.tenk + ",";
                }

                String _penaltyRtnAmt = "";
                if (_printObj.wPenaltyRtnAmountHKD != 0) {
                    _penaltyRtnAmt = Lang.txtPenaltyRtnAmount + " " +
                        __Convertor.Convert(Math.Round((decimal)_printObj.wPenaltyRtnAmountHKD, 0), null, null, null).ToString() +
                        Lang.tenk + ",";
                }
                if (_wAmount != "" && _penaltyRtnAmt != "")
                    _penaltyRtnAmt = _penaltyRtnAmt + "\n";

                String _rmk = Lang.txtOutStandingPartPrint + " " +
                    _IOconverter.Convert(_returnType, _converterParam.GetType(), _converterParam, null).ToString() + " " +

                    _wAmount +
                    _penaltyRtnAmt +

                    Lang.txtOutStandingPrint +
                    Lang.Amount + " " +
                    __Convertor.Convert(Math.Round((decimal)_outStanding, 0), null, null, null).ToString() +
                    Lang.tenk;

                RmkIOUOutStanding = _rmk;

                wAmount = Math.Round(_outStanding, 0).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
                wCAmount = _outStanding;//__WordConvertor.Convert(Math.Round((decimal)_outStanding, 0), null, null, null).ToString();

                VisRmkIOUOutStanding = System.Windows.Visibility.Visible;
                Borrower = rp.wBorrower;
                IsBusy = false;
            }
            else {
                Borrower = _printObj.wBorrower;
                IsBusy = false;
            }
            
        }

        private async void LoadAgent() {
            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.wAgentCodeIn
            };
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                CurrentItem = _rp.m_result;
            }
        }
        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewMarker",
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
            _dic.Add("wBorrower", GetField("wBorrower", 22));
            _dic.Add("wIDNo", GetField("wIDNo",22));
            _dic.Add("wCurDateTime1", GetField("wCurDateTime1",14));
            _dic.Add("wCurDateTime2", GetField("wCurDateTime2",14));
            _dic.Add("wAmount1", GetField("wAmount1",22));
            _dic.Add("wAmount2", GetField("wAmount2",22));
            _dic.Add("wRemark", GetField("wRemark",22));
            _dic.Add("wTitleContractNo", GetField("wTitleContractNo",12));
            _dic.Add("wIOUContractNo", GetField("wIOUContractNo",12));
            _dic.Add("wCashIOUContractNo", GetField("wCashIOUContractNo",24));
            _dic.Add("wTitle", GetField("wTitle",24));
            _dic.Add("wTitleRefNo", GetField("wTitleRefNo",12));
            _dic.Add("wRefNo", GetField("wRefNo",14));
            _dic.Add("wAgentCode", GetField("wAgentCode",14));
            _dic.Add("wCName", GetField("wCName",14));
            _dic.Add("wAgentStaff", GetField("wAgentStaff", 14));
            _dic.Add("wRmkIOUOutStanding", GetField("wRmkIOUOutStanding", 22));
            EleStyle = _dic;
        }

        #endregion private functions
    }
}
