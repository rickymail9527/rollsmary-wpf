using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Windows;
using System.Windows.Media.Imaging;

namespace RollsMary.Place.Model {

    public class FloorPlanDragDropModel : DragDropModelBase, IDropable, IDragable {
        //public Dictionary<int, >

        #region IDropable Members

        public string wDrag { get; set; }

        private DataList<CustItemModel> __wCustList = new DataList<CustItemModel>();

        public DataList<CustItemModel> wCustList {
            get { return __wCustList; }
            set { Set(() => wCustList, ref __wCustList, value); }
        }

        public string wCustName {
            get { return string.Join(", ", wCustList.Select(q => q.wCustName).ToArray()); }
        }

        private int __wCompNo;

        public int wCompNo {
            get { return __wCompNo; }
            set { Set(() => wCompNo, ref __wCompNo, value); }
        }


        private string __wCageCodeIn;
        public string wCageCodeIn {
            get { return __wCageCodeIn; }
            set { Set(() => wCageCodeIn, ref __wCageCodeIn, value); }
        }

        private string __wTableCodeIn;

        public string wTableCodeIn {
            get { return __wTableCodeIn; }
            set { Set(() => wTableCodeIn, ref __wTableCodeIn, value); }
        }

        private string __wRoomCName;

        public string wRoomCName {
            get { return __wRoomCName; }
            set { Set(() => wRoomCName, ref __wRoomCName, value); }
        }

        private string __wRoomEName;

        public string wRoomEName {
            get { return __wRoomEName; }
            set { Set(() => wRoomEName, ref __wRoomEName, value); }
        }

        private string __wTableCName;

        public string wTableCName {
            get { return __wTableCName; }
            set { Set(() => wTableCName, ref __wTableCName, value); }
        }

        private string __wTableEName;

        public string wTableEName {
            get { return __wTableEName; }
            set { Set(() => wTableEName, ref __wTableEName, value); }
        }

        private string __wRemark;

        public string wRemark {
            get { return __wRemark; }
            set { Set(() => wRemark, ref __wRemark, value); }
        }

        private char? __wStatus;

        public char? wStatus {
            get { return __wStatus; }
            set { Set(() => wStatus, ref __wStatus, value); }
        }

        private int __wBookingCount;

        public int wBookingCount {
            get { return __wBookingCount; }
            set { Set(() => wBookingCount, ref __wBookingCount, value); }
        }

        private int __wCustCount;

        public int wCustCount {
            get { return __wCustCount; }
            set { Set(() => wCustCount, ref __wCustCount, value); }
        }

        private string _wUsageStatus;
        public string wUsageStatus {
            get { return _wUsageStatus; }
            set { Set(() => wUsageStatus, ref _wUsageStatus, value); }
        }

        private string __wCompCName;

        public string wCompCName {
            get { return __wCompCName; }
            set { Set(() => wCompCName, ref __wCompCName, value); }
        }

        private string __wCompEName;

        public string wCompEName {
            get { return __wCompEName; }
            set { Set(() => wCompEName, ref __wCompEName, value); }
        }

        private int? __wCompSeq;

        public int? wCompSeq {
            get { return __wCompSeq; }
            set { Set(() => wCompSeq, ref __wCompSeq, value); }
        }

        private string __wUpdCName;

        public string wUpdCName {
            get { return __wUpdCName; }
            set { Set(() => wUpdCName, ref __wUpdCName, value); }
        }

        private string __wUpdEName;

        public string wUpdEName {
            get { return __wUpdEName; }
            set { Set(() => wUpdEName, ref __wUpdEName, value); }
        }

        private DateTime? __wUpdDt;

        public DateTime? wUpdDt {
            get { return __wUpdDt; }
            set { Set(() => wUpdDt, ref __wUpdDt, value); }
        }

        public Thickness wNameMargin {
            get { return new Thickness(0, (wHeight / 2) - 5, 0, 0); }
        }

        public int wTableZIndex {
            get { return SysInfo.IsTouchDevice ? -1 : 998; }
        }

        //public Thickness wDetailsMargin {
        //    get { return new Thickness(wWidth + 2, 0, 0, 0); }
        //}

        public int wDetailsLeft {
            get { return wWidth + 2; }
        }

        public int wDetailsTop {
            get { return 0; }
        }

        //public string wCustType {
        //    get {
        //        if (!string.IsNullOrEmpty(wShowType)) {
        //            return wShowType;
        //        }
        //        else {
        //            return wOperateType ?? "";
        //        }
        //    }
        //}

        public string wTableType {
            get {
                if (wUsageStatus == "OCC_TABLE")
                    return "OCC_TABLE";
                else if (wUsageStatus == "OCCUPIED") {
                    return "OCCUPIED";

                } else if (wUsageStatus == "BOOKED") {
                    return "BOOKED";
                } else {
                    return "EMPTY";
                }
            }
        }

        //public string wCustAmtType {
        //    get {
        //        if (wCustCapital > 100)
        //            return "L";
        //        else if (wCustCapital < 10)
        //            return "S";
        //        else
        //            return "N";
        //    }
        //}

        private decimal __wCustCapital = 0;

        public decimal wCustCapital {
            get { return __wCustCapital; }
            set { Set(() => wCustCapital, ref __wCustCapital, value); }
        }

        private decimal __wCustWinLoss = 0;

        public decimal wCustWinLoss {
            get { return __wCustWinLoss; }
            set { Set(() => wCustWinLoss, ref __wCustWinLoss, value); }
        }

        private decimal __wCustRolling = 0;

        public decimal wCustRolling {
            get { return __wCustRolling; }
            set { Set(() => wCustRolling, ref __wCustRolling, value); }
        }

        private string __wShowType = "";

        public string wShowType {
            get { return __wShowType; }
            set { Set(() => wShowType, ref __wShowType, value); }
        }

        private string __wOperateType = "";

        public string wOperateType {
            get { return __wOperateType; }
            set { Set(() => wOperateType, ref __wOperateType, value); }
        }

        private long __wSeatBitMask = 0;

        public long wSeatBitMask {
            get { return __wSeatBitMask; }
            set { Set(() => wSeatBitMask, ref __wSeatBitMask, value); }
        }

        public BitmapImage wImage {
            get {
                if (!string.IsNullOrEmpty(wType)) {
                    BitmapImage _source = new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;Component/Resources/Images/" + wType + ".png"));

                    Bitmap _bmp = Share.Global.Func.BitmapImage2Bitmap(_source);
                    System.Windows.Media.Color _typeColor = FloorPlanTableTypeLst.Options.Where(w => w.Key == wTableType).Select(s => s.Color.Color).FirstOrDefault();

                    if (_bmp != null)
                        for (int x = 0; x < _bmp.Width; x++) {
                            for (int y = 0; y < _bmp.Height; y++) {
                                Color _currColor = _bmp.GetPixel(x, y);
                                if (Color.Transparent.A != _currColor.A) {
                                    if (_typeColor != null) {
                                        if (_currColor.R == 123 && _currColor.G == 123 && _currColor.B == 123) {
                                            Color _newColor = Color.FromArgb(_typeColor.A, _typeColor.R, _typeColor.G, _typeColor.B);
                                            _bmp.SetPixel(x, y, _newColor);
                                        }
                                    }
                                }
                            }
                        }
                    return Share.Global.Func.BitmapToBitmapImage(_bmp);
                }
                return null;
            }
        }

        //Only drop CustItemModel
        Type IDropable.DataType {
            get { return this.GetType(); }
        }

        /// <summary>
        /// Drop data into this OrgElementViewModel
        /// </summary>
        void IDropable.Drop(object data, int index) {
            List<object> _objList = data as List<object>;
            if (_objList == null)
                return;

            List<CustItemModel> _custList = _objList.Where(w => w.GetType() == typeof(CustItemModel)).Select(s => s as CustItemModel).ToList();

            if (_custList.Count() == 2) {
                if (_custList[0].wCustWinLossTranRID > 0)
                    return;

                if ((_custList[1].wSeatID ?? 0) == 0)
                    return;

                _custList[1].wSeatID = _custList[0].wDisplayID;
                _custList[1].wTableCodeIn = _custList[0].wTableCodeIn;
                _custList[1].RowID = 0;

                if ((_custList[1].wSeatID ?? 0) > 0) {
                    wCustList.RemoveAt((int)_custList[1].wSeatID - 1);
                    wCustList.Insert((int)_custList[1].wSeatID - 1, _custList[1]);
                }
            }

            RaisePropertyChanged("wCustList");
        }

        void IDropable.DropEnter(object pObject) { }

        void IDropable.DropLeave(object pObject) { }

        void IDropable.TouchDown(object pObject) { }

        void IDropable.TouchUp(object pObject) { }

        #endregion IDropable Members

        #region IDragable Members

        Type IDragable.DataType {
            get {
                return typeof(FloorPlanDragDropModel);
            }
        }

        Type EnviornmentDataType {
            get {
                return null;
            }
        }

        Type IDragable.EnviornmentDataType {
            get {
                return null;
            }
        }

        void IDragable.Remove(object data) {
            if (data is CustItemModel) {
                CustItemModel _cust = data as CustItemModel;
                int _removeIdx = wCustList.IndexOf(_cust);
                long _custWinLossTranRID = _cust.wCustWinLossTranRID;
                string _tableCodeIn = _cust.wTableCodeIn;

                if (_removeIdx >= 0) {
                    wCustList.Remove(data as CustItemModel);
                    wCustList.Insert(_removeIdx, new CustItemModel() {
                        RowID = -1,
                        wCustWinLossTranRID = _custWinLossTranRID,
                        wTableCodeIn = _tableCodeIn,
                        wDisplayID = _removeIdx + 1,
                        wCustType = "EMPTY",
                        wCustAmtType = "EMPTY"
                    });
                }
            }
        }

        void IDragable.TouchLeave(object pObject) { }

        void IDragable.Drag(object pObject) {
            RaisePropertyChanged("wDrag");
        }

        #endregion IDragable Members
    }
}