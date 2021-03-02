using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Expense.Model.Messages;
using RollsMary.Expense.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Expense.ViewModel.Popup {
    public class HotelRoomPrintoutPreviewViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<HotelRoomPrintoutPreviewMessage> {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelRoomPrintoutPreviewViewModel>(TypeKey);
        }

        private ExpenseRepository _repository;
        public HotelRoomPrintoutPreviewViewModel() {
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HOTELROOMPREVIEW;


            base.TitleName = Lang.PrintPreview;
            ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        #region getter and setter
        private string _wDate;
        public string wDate {
            get { return _wDate; }
            set {
                Set(() => wDate, ref _wDate, value);
            }
        }

        private string _wCompany;
        public string wCompany {
            get { return _wCompany; }
            set { Set(() => wCompany, ref _wCompany, value); }
        }

        private string _wRoomType;
        public string wRoomType {
            get { return _wRoomType; }
            set { Set(() => wRoomType, ref _wRoomType, value); }
        }

        private string _wPageNum;
        public string wPageNum {
            get { return _wPageNum; }
            set {
                Set(() => wPageNum, ref _wPageNum, value);
                wPageNumStr = "P." + _wPageNum;
            }
        }

        private string _wPageNumStr;
        public string wPageNumStr {
            get { return _wPageNumStr; }
            set { Set(() => wPageNumStr, ref _wPageNumStr, value); }
        }

        private bool _isPrintBackground;
        public bool IsPrintBackground {
            get { return _isPrintBackground; }
            set { Set(() => IsPrintBackground, ref _isPrintBackground, value); }
        }
        #endregion

        protected override async void LoadData() {
            base.LoadData();
            if (_printObj.ItemLst != null) {
                Messenger.Default.Send(_printObj.ItemLst);
            }
            DataBind();
        }
        private void DataBind() {

        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "HotelRoomPrintoutPreview",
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
            _dic.Add("wDate", GetField("wDate", 16));
            _dic.Add("wCompany", GetField("wCompany", 16));
            _dic.Add("wRoomType", GetField("wRoomType", 16));
            _dic.Add("wPageNumStr", GetField("wPageNumStr", 16));

            EleStyle = _dic;
        }
    }
}
