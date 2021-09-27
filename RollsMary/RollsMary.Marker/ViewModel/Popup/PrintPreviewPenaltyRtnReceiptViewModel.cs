using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model.Messages;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model.Messages;
using RollsMary.Marker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
    public class PrintPreviewPenaltyRtnReceiptViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewPenaltyRtnReceiptMessage> {
        
        private IMarkerRepository _repository;
        public PrintPreviewPenaltyRtnReceiptViewModel(IMarkerRepository pRepository) {

            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIEWPENALTYRTNRECEIPT;
            //ModuleTitle = "Print Preview Penalty";

            //@@ModuleTitle = Lang.PrintPreview;

            base.TitleName = Lang.PrintPreview;
            base.Set_ViewModel();
        }

        #region getter and setter
        public string wAgentCode { get; set; }
        public string wCName { get; set; }

        public string wRefNo { get; set; }
        public DateTime wCurDateTime { get; set; }
        public decimal wTotPenaltyRtn { get; set; }
        public string wDepositor { get; set; }
        public string wIOUType { get;set; }
        #endregion 

        #region function

        protected override async void LoadData() {
            base.LoadData();
            if(_printObj == null)return;
            wRefNo = _printObj.wRefNo;
            wCurDateTime = _printObj.wCurDateTime ?? DateTime.Now;
            wTotPenaltyRtn = _printObj.wTotPenaltyRtn;
            wDepositor = _printObj.wDepositor;
            wIOUType = _printObj.wIOUType;

            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.wAgentCodeIn
            };
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                var _result = _rp.m_result;
                wCName = _result.wCName;
                wAgentCode = _result.wAgentCode;
            }
            DataBind();
        }

        private void DataBind() {
            RaisePropertyChanged("wAgentCode");
            RaisePropertyChanged("wCName");
            RaisePropertyChanged("wRefNo");
            RaisePropertyChanged("wCurDateTime");
            RaisePropertyChanged("wTotPenaltyRtn");
            RaisePropertyChanged("wDepositor");
            RaisePropertyChanged("wIOUType");
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewPenaltyRtnReceipt",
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
            _dic.Add("wAgentCode1", GetField("wAgentCode1", 36));
            _dic.Add("wAgentCode2", GetField("wAgentCode2", 24));
            _dic.Add("wRefNo", GetField("wRefNo", 22));
            _dic.Add("wPenaltyM", GetField("wPenaltyM", 22));
            _dic.Add("wAgentCode3", GetField("wAgentCode3", 24));
            _dic.Add("wCName", GetField("wCName", 24));
            _dic.Add("wCurDateTime", GetField("wCurDateTime", 15));
            _dic.Add("wTotPenaltyRtn1", GetField("wTotPenaltyRtn1", 24));
            _dic.Add("wTotPenaltyRtn2", GetField("wTotPenaltyRtn2", 22));
            _dic.Add("wChipTranTranTypeCR", GetField("wChipTranTranTypeCR", 24));
            _dic.Add("wRemark", GetField("wRemark", 20));
            _dic.Add("wDepositor", GetField("wDepositor", 20));
            EleStyle = _dic;
        }

        #endregion
    }
}
