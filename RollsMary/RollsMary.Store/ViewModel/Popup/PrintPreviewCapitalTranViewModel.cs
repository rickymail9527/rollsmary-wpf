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
    public class PrintPreviewCapitalTranViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewCapitalTranMessage> {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PrintPreviewCapitalTranViewModel>(TypeKey);
        }

        private IStoreRepository _repository;
        public PrintPreviewCapitalTranViewModel(IStoreRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIEWCAPITALTRAN;
            //ModuleTitle = "Print Preview CapitalTran";
            ModuleTitle = Lang.PrintPreview;
            base.TitleName = Lang.PrintPreview;

            base.Set_ViewModel();
        }

        #region getter and setter
        public string wBarcodeText { get; set; }
        // wcf
        public string wAgentCode { get; set; }
        public string wCName { get; set; }
        public string wIDNo { get; set; }

        // Vis
        public Visibility VisPrintSuncityWynn { get; set; }
        public Visibility VisPrint { get; set; }
        #endregion

        protected override async void LoadData() {
            base.LoadData();

            if (_printObj.wCompNo.Equals(60)) {
                VisPrint = Visibility.Collapsed;
                VisPrintSuncityWynn = Visibility.Visible;
            } else {
                VisPrint = Visibility.Visible;
                VisPrintSuncityWynn = Visibility.Collapsed;
            }

            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.pAgentCodeIn
            };
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                wAgentCode = _rp.m_result.wAgentCode;
                wCName = _rp.m_result.wCName;
                wIDNo = _rp.m_result.wIDNo;
            }

            if (_printObj.IsCallShowPrint) {
                ShowPrint();
            }
            // 重新绑定数据
            BindData();
        }
        private void ShowPrint() {
            switch (_printObj.wType) {
                case "M":
                    wBarcodeText += _printObj.wAgentCode + Lang.txtCapitalTranM;
                    break;
                case "F":
                    wBarcodeText += _printObj.wAgentCode + Lang.txtCapitalTranF;
                    break;
                case "Y":
                    wBarcodeText += _printObj.wAgentCode + Lang.txtCapitalTranY;
                    break;
                case "S":
                    wBarcodeText += _printObj.wAgentCode + Lang.txtCapitalTranS;
                    break;
                case "H":
                    wBarcodeText += _printObj.wAgentCode + Lang.txtCapitalTranH;
                    break;
                default:
                    wBarcodeText += _printObj.wAgentCode + Lang.txtCapitalTranM;
                    break;
            }
        }
        private void BindData() {
            RaisePropertyChanged("wBarcodeText");
            RaisePropertyChanged("wAgentCode");
            RaisePropertyChanged("wCName");
            RaisePropertyChanged("VisPrintSuncityWynn");
            RaisePropertyChanged("VisPrint");
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewCapitalTran",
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
            _dic.Add("wBarcodeText", GetField("wBarcodeText", 24));
            _dic.Add("wRefNo", GetField("wRefNo", 22));
            _dic.Add("wAgentCode", GetField("wAgentCode", 24));
            _dic.Add("wCName", GetField("wCName", 24));
            _dic.Add("wAmount1", GetField("wAmount1", 24));
            _dic.Add("wAmount2", GetField("wAmount2", 24));
            _dic.Add("wIOURef", GetField("wIOURef", 24));
            _dic.Add("wRemark", GetField("wRemark", 24));
            _dic.Add("wDepositor", GetField("wDepositor", 24));
            _dic.Add("wEmpty1", GetField("wEmpty1", 24));
            _dic.Add("wEmpty2", GetField("wEmpty2", 24));
            _dic.Add("wEmpty3", GetField("wEmpty3", 24));
            _dic.Add("wCurDateTime1", GetField("wCurDateTime1", 15));
            _dic.Add("wCurDateTime2", GetField("wCurDateTime2", 15));
            EleStyle = _dic;
        }
    }
}
