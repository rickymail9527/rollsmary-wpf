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
    public class PrintPreviewSpecialMarkerViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewSpecialMarkerMessage> {
        private IMarkerRepository _repository;
        public PrintPreviewSpecialMarkerViewModel(IMarkerRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIEWSPECIALMARKER;
            //ModuleTitle = "Print Preview Special Marker";
            //@@ModuleTitle = Lang.PrintPreview;

            base.TitleName = Lang.PrintPreview;
            base.Set_ViewModel();
        }

        #region getter and setter
        // mAgent 的属性
        public string wAgentCode { get; set; }
        public string wCName { get; set; }
        // message 传来的属性
        public string wRefNo { get; set; }
        public string wAgentStaff { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wRemark { get; set; }
        public string wBorrower { get; set; }
        public string wIDNo { get; set; }
        public decimal? wAmount { get; set; }

        #endregion 

        #region functions

        protected override async void LoadData() {
            base.LoadData();
            if (_printObj == null) return;
            wRefNo = _printObj.wRefNo;
            wAgentStaff = _printObj.wAgentStaff;
            wCurDateTime = _printObj.wCurDateTime;
            wRemark = _printObj.wRemark;
            wBorrower = _printObj.wBorrower;
            wIDNo = _printObj.wIDNo;
            wAmount = _printObj.wAmount;

            var _rt = new GetAgentByCodeInRt() {
                pAgentCodeIn = _printObj.wAgentCodeIn
            };
            var _rp = await _repository.GetAgentByCodeIn(_rt);
            if (_rp.m_result != null) {
                var _result = _rp.m_result;
                wAgentCode = _result.wAgentCode;
                wCName = _result.wCName;
            }
            DataBind();
        }

        private void DataBind() {
            RaisePropertyChanged("wAgentCode");
            RaisePropertyChanged("wCName");
            RaisePropertyChanged("wRefNo");
            RaisePropertyChanged("wAgentStaff");
            RaisePropertyChanged("wCurDateTime");
            RaisePropertyChanged("wRemark");
            RaisePropertyChanged("wBorrower");
            RaisePropertyChanged("wIDNo");
            RaisePropertyChanged("wAmount");
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewSpecialMarker",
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
            _dic.Add("wAgentCode1", GetField("wAgentCode1", 40));
            _dic.Add("wAgentCode2", GetField("wAgentCode2", 18));
            _dic.Add("wRefNo", GetField("wRefNo", 18));
            _dic.Add("wAgentCode3", GetField("wAgentCode3", 18));
            _dic.Add("wCName", GetField("wCName", 18));
            _dic.Add("wAgentStaff", GetField("wAgentStaff", 18));
            _dic.Add("wCurDateTime1", GetField("wCurDateTime1", 18));
            _dic.Add("wCurDateTime2", GetField("wCurDateTime2", 18));
            _dic.Add("wRemark", GetField("wRemark", 22));
            _dic.Add("wBorrower", GetField("wBorrower", 22));
            _dic.Add("wIDNo", GetField("wIDNo", 22));
            _dic.Add("wAmount1", GetField("wAmount1", 22));
            _dic.Add("wAmount2", GetField("wAmount2", 22));
            EleStyle = _dic;
        }

        #endregion 
    }
}
