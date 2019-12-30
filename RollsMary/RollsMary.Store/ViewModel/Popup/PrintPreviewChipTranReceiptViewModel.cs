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
    public class PrintPreviewChipTranReceiptViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewChipTranReceiptMessage> {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PrintPreviewChipTranReceiptViewModel>(TypeKey);
        }

        private IStoreRepository _repository;
        public PrintPreviewChipTranReceiptViewModel(IStoreRepository pRepository) {
            _repository = pRepository;
            CBShowBalance = false;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIECHIPTRANRECEIPT;
            //ModuleTitle = "Print Preview ChipTran Receipt";
            ModuleTitle = Lang.PrintPreview;
            base.TitleName = Lang.PrintPreview;

            base.Set_ViewModel();
        }

        #region setter and getter

        private Visibility _visBalance;
        public Visibility VisBalance {
            get { return _visBalance; }
            set { Set(() => VisBalance, ref _visBalance, value); }
        }

        private Visibility _VisWithdraw;
        public Visibility VisWithdraw {
            get { return _VisWithdraw; }
            set { Set(() => VisWithdraw, ref _VisWithdraw, value); }
        }

        private bool _CBShowBalance;
        public bool CBShowBalance {
            get { return _CBShowBalance; }
            set {
                Set(() => CBShowBalance, ref _CBShowBalance, value);
                VisBalance = value ? Visibility.Visible : Visibility.Collapsed;
            }
        }
        public GetAgentByCodeInResult CurrentItem { get; set; }

        #endregion

        protected override async void LoadData() {
            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.pAgentCodeIn
            };
            VisWithdraw = (_printObj.wTranType == "CR" ? Visibility.Visible : Visibility.Collapsed);
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                CurrentItem = _rp.m_result;
            }
            DataBind();

            base.LoadData();
        }
        private void DataBind() {
            RaisePropertyChanged("CurrentItem");
            RaisePropertyChanged("VisWithdraw");
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewChipTranReceipt",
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
            _dic.Add("wCashChip1", GetField("wCashChip1", 24));
            _dic.Add("wCurrCName", GetField("wCurrCName", 20));
            _dic.Add("wCashChip2", GetField("wCashChip2", 20));
            _dic.Add("WithdrawS", GetField("WithdrawS", 24));
            _dic.Add("wRemarkS", GetField("wRemarkS", 18));
            _dic.Add("wDepositor", GetField("wDepositor", 20));
            _dic.Add("wRemark", GetField("wRemark", 20));
            _dic.Add("wChipTranCompanyTotalAmountS", GetField("wChipTranCompanyTotalAmountS", 20));
            _dic.Add("wGrpTotAmt_Cash", GetField("wGrpTotAmt_Cash", 20));
            _dic.Add("wTenkS", GetField("wTenkS", 20));
            EleStyle = _dic;
        }
    }
}
