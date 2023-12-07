using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.Store.Model.Message;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System.Collections.Generic;

namespace RollsMary.Store.ViewModel.Popup {
    public class PrintPreviewChipTranCardViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewChipTranCardMessage> {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PrintPreviewChipTranCardViewModel>(TypeKey);
        }

        private IStoreRepository _repository;
        public PrintPreviewChipTranCardViewModel(IStoreRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIECHIPTRANCARD;
            //ModuleTitle = "Print Preview ChipTran Card";
            ModuleTitle = Lang.PrintPreview;
            base.TitleName = Lang.PrintPreview;

            base.Set_ViewModel();
        }

        #region getter and setter
        public string wPrintCardPageNumber { get; set; }
        public GetAgentByCodeInResult CurrentItem { get; set; }

        #endregion

        protected override async void LoadData() {
            base.LoadData();
            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.pAgentCodeIn
            };

            if (_printObj.wPrtRow == 1) {
                wPrintCardPageNumber = _printObj.wPrtPage.ToString();
            } else {
                if (CurrentItem == null) {
                    CurrentItem = new GetAgentByCodeInResult();
                }
                CurrentItem.wCName = _printObj.wCName;
            }
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                CurrentItem = _rp.m_result;
            }
            DataBind();
        }
        private void DataBind() {
            RaisePropertyChanged("wPrintCardPageNumber");
            RaisePropertyChanged("CurrentItem");
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewChipTranCard",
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
            _dic.Add("wCName", GetField("wCName", 20));
            _dic.Add("wPrintCardPageNumber", GetField("wPrintCardPageNumber", 20));
            _dic.Add("wCurDateTime1", GetField("wCurDateTime1", 12));
            _dic.Add("wCurDateTime2", GetField("wCurDateTime2", 12));
            _dic.Add("wCashChip1", GetField("wCashChip1", 12));
            _dic.Add("wCashChip2", GetField("wCashChip2", 12));
            _dic.Add("wTotSetAmt_Cash", GetField("wTotSetAmt_Cash", 12));
            _dic.Add("wClientSign", GetField("wClientSign", 12));
            _dic.Add("wCompanySign", GetField("wCompanySign", 12));
            _dic.Add("wRemark", GetField("wRemark", 12));

            EleStyle = _dic;
        }
    }
}
