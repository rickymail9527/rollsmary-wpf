using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.Store.Model.Message;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System.Collections.Generic;
using System.Windows;

namespace RollsMary.Store.ViewModel.Popup {
    public class PrintPreviewCapitalTranBReceiptViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewCapitalTranBReceiptMessage> {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PrintPreviewCapitalTranBReceiptViewModel>(TypeKey);
        }

        private IStoreRepository _repository;
        public PrintPreviewCapitalTranBReceiptViewModel(IStoreRepository pRepository) {
            _repository = pRepository;
            CBShowBalance = false;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIEWCAPITALTRANBRECEIPT;
            //ModuleTitle = "Print Preview CapitalTran BReceipt";
            ModuleTitle = Lang.PrintPreview;

            base.TitleName = Lang.PrintPreview;

            base.Set_ViewModel();
        }

        #region setter and getter

        private string _wCName;
        public string wCName {
            get { return _wCName; }
            set { Set(() => wCName, ref _wCName, value); }
        }

        private string _wAgentCode1;
        public string wAgentCode1 {
            get { return _wAgentCode1; }
            set { Set(() => wAgentCode1, ref _wAgentCode1, value); }
        }

        private string _wAgentCode2;
        public string wAgentCode2 {
            get { return _wAgentCode2; }
            set { Set(() => wAgentCode2, ref _wAgentCode2, value); }
        }

        private Visibility _VisWithdraw;
        public Visibility VisWithdraw {
            get { return _VisWithdraw; }
            set { Set(() => VisWithdraw, ref _VisWithdraw, value); }
        }

        private Visibility _visBalance;
        public Visibility VisBalance {
            get { return _visBalance; }
            set { Set(() => VisBalance, ref _visBalance, value); }
        }
        private bool _CBShowBalance;
        public bool CBShowBalance {
            get { return _CBShowBalance; }
            set {
                Set(() => CBShowBalance, ref _CBShowBalance, value);
                VisBalance = value ? Visibility.Visible : Visibility.Collapsed;
            }
        }
        #endregion

        protected override async void LoadData() {
            base.LoadData();
            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.pAgentCodeIn
            };
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                wAgentCode1 = wAgentCode2 = _rp.m_result.wAgentCode;
                wCName = _rp.m_result.wCName;
                RaisePropertyChanged("wAgentCode");
                RaisePropertyChanged("wCName");
            }
            if (_printObj.IsCallShowPrintFn) {
                ShowPrint();
            } else if (_printObj.IsCallShowPrintFnWidthAmt) {
                ShowPrint(_printObj.pAmt);
            }
        }

        private void ShowPrint(decimal pAmt) {
            if (_printObj.wAmount < 0) {
                pAmt = -1 * _printObj.wAmount;
            } else {
                pAmt = _printObj.wAmount;
            }
            Msg.wAmount = pAmt;
            ShowPrint();
        }

        private void ShowPrint() {
            switch (_printObj.wType) {
                case "M":
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranM;
                    break;
                case "F":
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranF;
                    break;
                case "Y":
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranY;
                    break;
                case "S":
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranS;
                    break;
                case "C":
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranC;
                    break;
                case "H":
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranH;
                    break;
                case "O":
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranO;
                    break;
                default:
                    wAgentCode2 += _printObj.wAgentCode + Lang.txtCapitalTranM;
                    break;
            }

            VisWithdraw = (_printObj.wTranType == "CR" ? Visibility.Visible : Visibility.Collapsed);
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewCapitalTranBReceipt",
                Top = 10,
                wCompGroupID = LoginInfo.wCompGroupID ?? string.Empty,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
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
            _dic.Add("wAgentCode1", GetField("wAgentCode1", 36));
            _dic.Add("wAgentCode2", GetField("wAgentCode2", 24));
            _dic.Add("wRefNo", GetField("wRefNo", 22));
            _dic.Add("wCurDateTime", GetField("wCurDateTime", 15));
            _dic.Add("wAgentCode3", GetField("wAgentCode3", 24));
            _dic.Add("wCName", GetField("wCName", 24));
            _dic.Add("wAmount", GetField("wAmount", 24));
            _dic.Add("wRemarkS", GetField("wRemarkS", 20));
            _dic.Add("wDepositor", GetField("wDepositor", 20));
            _dic.Add("wRemark", GetField("wRemark", 20));
            _dic.Add("wCurrCName", GetField("wCurrCName", 20));
            _dic.Add("wAmountS", GetField("wAmountS", 20));
            _dic.Add("wChipTranCompanyTotalAmountS", GetField("wChipTranCompanyTotalAmountS", 20));
            _dic.Add("wGrpTotAmt", GetField("wGrpTotAmt", 20));
            _dic.Add("wTenkS", GetField("wTenkS", 20));
            _dic.Add("wWithdrawS", GetField("wWithdrawS", 20));
            EleStyle = _dic;
        }
    }
}
