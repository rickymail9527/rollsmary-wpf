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
    public class PrintPreviewChipTranViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewChipTranMessage> {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PrintPreviewChipTranViewModel>(TypeKey);
        }

        private IStoreRepository _repository;
        public PrintPreviewChipTranViewModel(IStoreRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIECHIPTRAN;
            //ModuleTitle = "Print Preview ChipTran";
            ModuleTitle = Lang.PrintPreview;
            base.TitleName = Lang.PrintPreview;

            base.Set_ViewModel();
        }

        #region getter and setter
        public Visibility VisPrintSuncityWynn { get; set; }
        public Visibility VisPrint { get; set; }
        public Visibility VisWynnRefNo { get; set; }
        public Visibility VisRefNo { get; set; }

        public GetAgentByCodeInResult CurrentItem { get; set; }
        #endregion

        protected override async void LoadData() {
            base.LoadData();
            VisPrint = Visibility.Visible;
            VisPrintSuncityWynn = Visibility.Collapsed;
            if (_printObj.wRefNo.Contains("D") && _printObj.wRefNo.Contains("DA") != true) {
                VisWynnRefNo = Visibility.Visible;
                VisRefNo = Visibility.Visible;
            } else {
                VisWynnRefNo = Visibility.Collapsed;
                VisRefNo = Visibility.Collapsed;
            }

            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.pAgentCodeIn
            };
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                CurrentItem = _rp.m_result;
            }


            BindData();
        }

        private void BindData() {
            RaisePropertyChanged("VisPrintSuncityWynn");
            RaisePropertyChanged("VisPrint");
            RaisePropertyChanged("VisWynnRefNo");
            RaisePropertyChanged("VisRefNo");
            RaisePropertyChanged("CurrentItem");
        }
        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewChipTran",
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
            _dic.Add("wAgentCode1", GetField("wAgentCode1", 18));
            _dic.Add("wBarcodeText", GetField("wBarcodeText", 15));
            _dic.Add("wRefNo", GetField("wRefNo", 18));
            _dic.Add("wAgentCode2", GetField("wAgentCode2", 18));
            _dic.Add("wCName", GetField("wCName", 18));
            _dic.Add("wAmount1", GetField("wAmount1", 18));
            _dic.Add("wAmount2", GetField("wAmount2", 18));
            _dic.Add("wIOURef", GetField("wIOURef", 18));
            _dic.Add("wRemark", GetField("wRemark", 18));
            _dic.Add("wDepositor", GetField("wDepositor", 18));
            _dic.Add("wEmpty1", GetField("wEmpty1", 18));
            _dic.Add("wEmpty2", GetField("wEmpty2", 18));
            _dic.Add("wEmpty3", GetField("wEmpty3", 18));
            _dic.Add("wCurDateTime1", GetField("wCurDateTime1", 18));
            _dic.Add("wCurDateTime2", GetField("wCurDateTime2", 18));

            EleStyle = _dic;
        }

    }
}
