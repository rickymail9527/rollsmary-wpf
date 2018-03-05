using RollsMary.Base.Model;
using RollsMary.Place.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;

namespace RollsMary.Place.Model {

    public class CustItemModel : DragDropModelBase, IDragable, IDropable, INotifyPropertyChanged {
        //public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;

        //protected void RaisePropertyChanged(string propertyName) {
        //    System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
        //    if ((propertyChanged != null)) {
        //        propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
        //    }
        //}

        public CustItemModel() {
            PropertyChanged += CustItemModel_PropertyChanged;
        }

        ~CustItemModel() {
            PropertyChanged -= CustItemModel_PropertyChanged;
        }

        private void CustItemModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wLeft") {
                RaisePropertyChanged("wSeatLeft");
                RaisePropertyChanged("wLineX1");
            } else if (e.PropertyName == "wTop") {
                RaisePropertyChanged("wSeatTop");
                RaisePropertyChanged("wLineY1");
            }
            //else if (e.PropertyName == "wSeatTextLeft") {
            //    RaisePropertyChanged("wTextLeft");
            //    RaisePropertyChanged("wLineX2");
            //}
            //else if (e.PropertyName == "wSeatTextTop") {
            //    RaisePropertyChanged("wTextTop");
            //    RaisePropertyChanged("wLineY2");
            //}

            //wSeatTextLeft和wSeatTextTop同時change的時候才RaiseProperty
              else if (e.PropertyName == "wIsTextLocChanged") {
                RaisePropertyChanged("wTextLeft");
                RaisePropertyChanged("wLineX2");
                RaisePropertyChanged("wTextTop");
                RaisePropertyChanged("wLineY2");
            } else if (e.PropertyName == "wDeltaRotation") {
                RaisePropertyChanged("wLineX2");
                RaisePropertyChanged("wLineY2");
            }
        }

        public static Dictionary<int, System.Drawing.Point> SeatLocationDict = new Dictionary<int, System.Drawing.Point>() {
            {1, new System.Drawing.Point() {X=25,Y=-27 } },
            {2, new System.Drawing.Point() {X=-2,Y=-17} },
            {3, new System.Drawing.Point() {X=-22,Y=2} },
			//20171212 場面V1,V2,PitPad和之後的新版pitpad也需移走4號位
            {5, new System.Drawing.Point() {X=-32,Y=31 } },
            {6, new System.Drawing.Point() {X=-32,Y=61} },
            {7, new System.Drawing.Point() {X=-23,Y=90} },
            {8, new System.Drawing.Point() {X=-3,Y=112} },
            {9, new System.Drawing.Point() {X=25,Y=122 } }
        };

        public long wCustWinLossTranRID { get; set; }

        public string wCustName { get; set; }

        private double __wDisplayScale = 1;
        public double wDisplayScale {
            get {
                return __wDisplayScale;
            }
            set {
                __wDisplayScale = value;
                RaisePropertyChanged("wDisplayScale");
            }

        }

        private int? __wSeatID = 0;

        public int? wSeatID {
            get { return __wSeatID; }
            set {
                __wSeatID = value;
                RaisePropertyChanged("wSeatID");
                RaisePropertyChanged("wSeatLeft");
                RaisePropertyChanged("wSeatTop");
            }
        }

        public string wTableCodeIn { get; set; }

        private int __wDisplayID = 0;

        public int wDisplayID {
            get { return __wDisplayID; }
            set {
                __wDisplayID = value;
                RaisePropertyChanged("wDisplayID");
                RaisePropertyChanged("wSeatLeft");
                RaisePropertyChanged("wSeatTop");
            }
        }

        private string __wShowType = "";

        public string wShowType {
            get { return __wShowType; }
            set {
                __wShowType = value;
                RaisePropertyChanged("wShowType");
                RaisePropertyChanged("wCustType");
            }
        }

        private string __wOperateType = "";

        public string wOperateType {
            get { return __wOperateType; }
            set {
                __wOperateType = value;
                RaisePropertyChanged("wOperateType");
                RaisePropertyChanged("wCustType");
            }
        }

        private string __wPlayType = "";

        public string wPlayType {
            get { return __wPlayType; }
            set {
                __wPlayType = value;
                RaisePropertyChanged("wPlayType");
                RaisePropertyChanged("wCustType");
            }
        }

        private decimal __wCustCapital = 0;

        public decimal wCustCapital {
            get {
                return __wCustCapital;
            }
            set { __wCustCapital = value; RaisePropertyChanged("wCustCapital"); }
        }

        private decimal __wCustRolling = 0;

        public decimal wCustRolling {
            get { return __wCustRolling; }
            set { __wCustRolling = value; RaisePropertyChanged("wCustRolling"); }
        }

        public decimal __wCustWinLoss = 0;

        public decimal wCustWinLoss {
            get { return __wCustWinLoss; }
            set {
                __wCustWinLoss = value; RaisePropertyChanged("wCustWinLoss");
            }
        }

        public string wCurrCode { get; set; }

        private string __wRollTypeCode { get; set; }
        public string wRollTypeCode { get { return __wRollTypeCode; } set { __wRollTypeCode = value; RaisePropertyChanged("wRollTypeCode"); } }

        private string __wCustType = "";

        public string wCustType {
            get {
                if (!string.IsNullOrEmpty(wShowType)) {
                    return wShowType;
                } else if (!string.IsNullOrEmpty(wOperateType)) {
                    return wOperateType ?? __wCustType;
                } else if (!string.IsNullOrEmpty(wPlayType)) {
                    return wPlayType ?? __wCustType;
                } else {
                    return __wCustType;
                }
            }
            set {
                __wCustType = value;
            }
        }

        private string __wCustAmtType = "";

        public string wCustAmtType {
            get {
                if (wCustCapital > 100)
                    return "L";
                else if (wCapitalAmt > 0) {
                    return "S";
                } else
                    return __wCustAmtType;
                //else if (wCustCapital < 10)
                //    return "S";
                //else
                //    return "N";
            }

            set { __wCustAmtType = value; }
        }

        private double wMultiplyValue {
            get {
                double _rtn = 0;
                if (double.TryParse(Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == "FLOOR_PLAN_MULTIPLE_VALUE").Select(s => s.wValue).FirstOrDefault() ?? "", out _rtn))
                    return _rtn;
                else
                    return 1;
            }
        }

        private int __wOrgSeatLeft = 0;

        //wOrgSeatLeft是保存一開始加載的位置，只是用來判斷座位是否移動，沒有其他的座位
        public int wOrgSeatLeft {
            get {
                return __wOrgSeatLeft;
            }
            set {
                __wOrgSeatLeft = value;
            }
        }

        private int __wOrgSeatTop = 0;

        //wOrgSeatTop是保存一開始加載的位置，只是用來判斷座位是否移動，沒有其他的座位
        public int wOrgSeatTop {
            get {
                return __wOrgSeatTop;
            }
            set {
                __wOrgSeatTop = value;
            }
        }

        public int wSeatLeft {
            get {
                int _displaySeatID = (wSeatID ?? 0) == 0 ? wDisplayID : (int)wSeatID;
                //Fix 平面圖的Bug: 只係Load到星際, 其他場都load唔到  佢地表示底圖都set唔到 2018-02-11 11:24
                return (int)((_displaySeatID > 0 && _displaySeatID <= 9 && SeatLocationDict.ContainsKey(_displaySeatID) ? SeatLocationDict[(int)_displaySeatID].X : 0) * wMultiplyValue) + wLeft;
            }
        }

        public int wSeatTitleLeft {
            get { return (int)(10 * wMultiplyValue); }
        }

        public int wSeatTop {
            get {
                int _displaySeatID = (wSeatID ?? 0) == 0 ? wDisplayID : (int)wSeatID;
                //Fix 平面圖的Bug: 只係Load到星際, 其他場都load唔到  佢地表示底圖都set唔到 2018-02-11 11:24     
                return (int)((_displaySeatID > 0 && _displaySeatID <= 9 && SeatLocationDict.ContainsKey(_displaySeatID) ? SeatLocationDict[(int)_displaySeatID].Y : 0) * wMultiplyValue) + wTop;
            }
        }

        public int wSeatTitleTop {
            get { return 0; }
        }

        private double __wTextLeft = -200;

        /// <summary>
        /// seat 上顯示的 agnet code 等 資料的左上角位置的 left
        /// </summary>
        public double wTextLeft {
            get {
                double _StartTextLeft = __wTextLeft;
                if (__wTextLeft == -200) {
                    __wTextLeft = wSeatLeft + (int)(Math.Cos(wDisplayRotation * (Math.PI / 180.0)) * 22) - 75;
                    wOutSeatTextLeft = __wTextLeft;
                }
                if (!wIsNeedChangeSeatLoc) {
                    //__wTextLeft = wSeatTextLeft;
                    double _wTextMovingWidth = 0;
                    double.TryParse(wTextMovingWidth, out _wTextMovingWidth);
                    if (_wTextMovingWidth > 0) {
                        //在半徑為_wTextMovingWidth的圓內，中心為桌子的中心，即（wWidth/2,wHeight/2）
                        if (Math.Pow(wSeatTextLeft - wWidth / 2, 2) + Math.Pow(wSeatTextTop - wHeight / 2, 2) > Math.Pow(_wTextMovingWidth, 2)) {
                            __wTextLeft = Math.Sqrt(Math.Pow(_wTextMovingWidth, 2) / (1 + Math.Pow((wSeatTextTop - wHeight / 2) / (wSeatTextLeft - wWidth / 2), 2)));
                            double _EndTextLeft = __wTextLeft;
                            if (wSeatTextLeft - wWidth / 2 < 0)
                                __wTextLeft = -1 * __wTextLeft;

                            __wTextLeft = __wTextLeft + wWidth / 2;
                        } else {
                            __wTextLeft = wSeatTextLeft;
                        }
                        wOutSeatTextLeft = __wTextLeft;
                    }
                }
                return Convert.ToInt32(__wTextLeft);
            }
            set {
                __wTextLeft = value;
                //如果一開始座位上有客人的話，需要賦值給wOutSeatTextLeft,要不然在第一次Get的時候wSeatTextLeft為-1，會有一個跳變的過程
                wOutSeatTextLeft = __wTextLeft;
            }
        }

        private double __wTextTop = 0;

        /// <summary>
        /// seat 上顯示的 agnet code 等 資料的左上角位置的 left
        /// </summary>
        public double wTextTop {
            get {
                if (__wTextTop == 0) {
                    __wTextTop = (wSeatTop - (int)(Math.Sin(wDisplayRotation * (Math.PI / 180.0)) * 22));
                    wOutSeatTextTop = __wTextTop;
                }
                if (!wIsNeedChangeSeatLoc) {
                    //__wTextTop = wSeatTextTop;
                    double _wTextMovingHeight = 0;
                    double.TryParse(wTextMovingHeight, out _wTextMovingHeight);
                    if (_wTextMovingHeight > 0) {
                        //在半徑為_wTextMovingWidth的圓內，中心為桌子的中心，即（wWidth/2,wHeight/2）
                        if (Math.Pow(wSeatTextLeft - wWidth / 2, 2) + Math.Pow(wSeatTextTop - wHeight / 2, 2) > Math.Pow(_wTextMovingHeight, 2)) {
                            __wTextTop = Math.Sqrt(Math.Pow(_wTextMovingHeight, 2) / (1 + Math.Pow((wSeatTextLeft - wWidth / 2) / (wSeatTextTop - wHeight / 2), 2)));
                            if (wSeatTextTop - wHeight / 2 < 0)
                                __wTextTop = -1 * __wTextTop;

                            __wTextTop = __wTextTop + wHeight / 2;
                        } else {
                            __wTextTop = wSeatTextTop;
                        }
                        wOutSeatTextTop = __wTextTop;
                    }
                }
                return Convert.ToInt32(__wTextTop);
            }
            set {
                __wTextTop = value;
                //如果一開始座位上有客人的話，需要賦值給wOutSeatTextTop,要不然在第一次Get的時候wSeatTextTop為-1，會有一個跳變的過程
                wOutSeatTextTop = __wTextTop;
            }
        }

        private double __wLineX1 = 0;
        public double wLineX1 {
            get {
                __wLineX1 = wSeatLeft + 11;
                return __wLineX1;
            }
            set { __wLineX1 = value; }
        }

        private double __wLineY1 = 0;
        public double wLineY1 {
            get {
                __wLineY1 = wSeatTop + 11;
                return __wLineY1;
            }
            set { __wLineY1 = value; }
        }
        private double __wLineX2 = 0;
        public double wLineX2 {
            get {

                __wLineX2 = wTextLeft;
                return __wLineX2;
            }
            set { __wLineX2 = value; }
        }

        private double __wLineY2 = 0;
        public double wLineY2 {
            get {
                __wLineY2 = wTextTop;
                return __wLineY2;
            }
            set { __wLineY2 = value; }
        }



        public string wTextTableCName { get; set; }

        private string __wSeatText = string.Empty;
        public string wSeatText {
            get {
                return __wSeatText = (wSeatID.HasValue && wSeatID > 0) ? string.Format("{0} {1} {2}", wAgentCode, wCustName, wCapitalStr) : string.Empty;
            }
            set {
                __wSeatText = value;
                RaisePropertyChanged("wSeatText");
            }
        }
        //private bool __wShowPopup = false;
        //public bool wShowPopup {
        //    get { return __wShowPopup; }
        //    set { __wShowPopup = value; RaisePropertyChanged("wShowPopup"); }
        //}

        public bool wShowPopup {
            get { return (wIsPopupMouseEnter || wIsCustomerMouseEnter) && wCustWinLossTranRID > 0; }
            set {
                if (!value) {
                    wIsPopupMouseEnter = false;
                    wIsCustomerMouseEnter = false;

                    RaisePropertyChanged("wShowPopup");
                }
            }
        }

        private bool __wIsPopupMouseEnter = false;

        public bool wIsPopupMouseEnter {
            get { return __wIsPopupMouseEnter; }
            set {
                __wIsPopupMouseEnter = value;
                RaisePropertyChanged("wShowPopup");
            }
        }

        private bool __wIsCustomerMouseEnter = false;

        public bool wIsCustomerMouseEnter {
            get { return __wIsCustomerMouseEnter; }
            set {
                __wIsCustomerMouseEnter = value;
                RaisePropertyChanged("wShowPopup");
            }
        }

        private string __wAgentCode = "";

        public string wAgentCode {
            get { return __wAgentCode; }
            set {
                __wAgentCode = value;
                RaisePropertyChanged("wAgentCode");
                RaisePropertyChanged("wAgentTitle");
            }
        }

        private string __wAgentName = "";

        public string wAgentName {
            get { return __wAgentName; }
            set {
                __wAgentName = value;
                RaisePropertyChanged("wAgentName");
                RaisePropertyChanged("wAgentTitle");
            }
        }

        private string __wAgentCodeIn = "";

        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                __wAgentCodeIn = value;
                RaisePropertyChanged("wAgentCodeIn");
            }
        }

        private string __wAccountType = "";

        public string wAccountType {
            get { return __wAccountType; }
            set {
                __wAccountType = value;
                RaisePropertyChanged("wAccountType");
                RaisePropertyChanged("ShowBrdAccountType");
            }
        }

        private string __wLevelType = "";

        public string wLevelType {
            get { return __wLevelType; }
            set {
                __wLevelType = value;
                RaisePropertyChanged("wLevelType");
                RaisePropertyChanged("ShowBrdLevelType");
            }
        }

        private string __wAgentType = "";

        public string wAgentType {
            get { return __wAgentType; }
            set {
                __wAgentType = value;
                RaisePropertyChanged("wAgentType");
                RaisePropertyChanged("ShowBrdAgentType");
                RaisePropertyChanged("wAgentTypeStr");
            }
        }

        public string wAgentTypeStr {
            get { return AgentAccountTypeLst.Options_All.Where(w => w.Key == wAccountType).Select(s => s.Title).FirstOrDefault() ?? ""; }
        }

        private char __wStoreLock = '\0';

        public char wStoreLock {
            get { return __wStoreLock; }
            set {
                __wStoreLock = value;
                RaisePropertyChanged("wStoreLock");
                RaisePropertyChanged("ShowBrdStoreLock");
            }
        }

        private decimal __wGrpTotAmt_Cash = 0;

        public decimal wGrpTotAmt_Cash {
            get { return __wGrpTotAmt_Cash; }
            set {
                __wGrpTotAmt_Cash = value;
                RaisePropertyChanged("wGrpTotAmt_Cash");
                RaisePropertyChanged("ShowBrdHighDeposit");
            }
        }

        private decimal __wMthInterestAmt = 0;

        public decimal wMthInterestAmt {
            get { return __wMthInterestAmt; }
            set {
                __wMthInterestAmt = value;
                RaisePropertyChanged("wMthInterestAmt");
                RaisePropertyChanged("ShowBrdHighDeposit");
                RaisePropertyChanged("ShowBrdShareInt");
            }
        }

        private decimal __wCapitalAmt = 0;

        public decimal wCapitalAmt {
            get { return __wCapitalAmt; }
            set {
                __wCapitalAmt = value;
                RaisePropertyChanged("wCapitalAmt");
                RaisePropertyChanged("ShowBrdShare");
                RaisePropertyChanged("wCapitalStr");
            }
        }

        public string wCapitalStr {
            get {
                return __wCapitalAmt > 0 ? "(" + __wCapitalAmt.ToString(ConstantString.STR_AMT_ZEROFOUR_FORMAT) + Lang.global_txtTenk + ")" : "";
            }
        }

        private DateTime __wCreateDate = DateTime.MinValue;

        public DateTime wCreateDate {
            get { return __wCreateDate; }
            set {
                __wCreateDate = value;
                RaisePropertyChanged("wCreateDate");
                RaisePropertyChanged("ShowBrdNew");
            }
        }

        public string wAgentTitle {
            get { return wAgentCode + " " + wAgentName; }
        }

        public bool ShowBrdAccountType {
            get {
                return string.IsNullOrEmpty(wAccountType) ? false : true;
            }
        }

        public bool ShowBrdAgentType {
            get {
                return !string.IsNullOrEmpty(wAgentType) ? true : false;
            }
        }

        public bool ShowBrdHighDeposit {
            get {
                return ((wGrpTotAmt_Cash) + (wMthInterestAmt)) >= 10000000 ? true : false;
            }
        }

        public bool ShowBrdLevelType {
            get {
                return !string.IsNullOrEmpty(wLevelType) ? true : false;
            }
        }

        public bool ShowBrdNew {
            get {
                return DateTime.UtcNow.AddHours(8).Subtract(wCreateDate).Days < 15 ? true : false;
            }
        }

        public bool ShowBrdShare {
            get {
                return wCapitalAmt > 0 ? true : false;
            }
        }

        public bool ShowBrdShareInt {
            get {
                return wMthInterestAmt > 0 ? true : false;
            }
        }

        public bool ShowBrdStoreLock {
            get {
                return wStoreLock == 'Y' ? true : false;
            }
        }

        private string __wCapitalRemark = "";

        public string wCapitalRemark {
            get { return __wCapitalRemark; }
            set { __wCapitalRemark = value; RaisePropertyChanged("wCapitalRemark"); }
        }

        private string __wStartDateTimeStr = "";

        public string wStartDateTimStr {
            get { return __wStartDateTimeStr; }
            set { __wStartDateTimeStr = value; RaisePropertyChanged("wStartDateTimStr"); }
        }


        private char? __wIsGambleTableUp;
        /// <summary>
        /// 升紅
        /// </summary>
        public char? wIsGambleTableUp {
            get { return __wIsGambleTableUp; }
            set { __wIsGambleTableUp = value; RaisePropertyChanged("wIsGambleTableUp"); }
        }

        private char? __wIsShareGame;
        /// <summary>
        /// 股東自賭
        /// </summary>
        public char? wIsShareGame {
            get { return __wIsShareGame; }
            set { __wIsShareGame = value; RaisePropertyChanged("wIsShareGame"); }
        }

        private string __wCustRemark = "";
        /// <summary>
        /// 客人特徵
        /// </summary>
        public string wCustRemark {
            get { return __wCustRemark; }
            set { __wCustRemark = value; RaisePropertyChanged("wCustRemark"); }
        }

        private string __wLikeRemark = "";
        /// <summary>
        /// 客人喜好
        /// </summary>
        public string wLikeRemark {
            get { return __wLikeRemark; }
            set { __wLikeRemark = value; RaisePropertyChanged("wLikeRemark"); }
        }

        private string __wWLRemark = "";
        /// <summary>
        /// 備註
        /// </summary>
        public string wWLRemark {
            get { return __wWLRemark; }
            set { __wWLRemark = value; RaisePropertyChanged("wWLRemark"); }
        }

        private string __wFollowStaff = "";
        /// <summary>
        /// 跟單員工
        /// </summary>
        public string wFollowStaff {
            get { return __wFollowStaff; }
            set { __wFollowStaff = value; RaisePropertyChanged("wFollowStaff"); }
        }

        private string __wCardCode = "";
        /// <summary>
        /// 賭場卡
        /// </summary>
        public string wCardCode {
            get { return __wCardCode; }
            set { __wCardCode = value; RaisePropertyChanged("wCardCode"); }
        }



        Type IDragable.DataType {
            get { return typeof(FloorPlanDragDropModel); }
        }

        Type IDragable.EnviornmentDataType {
            get { return typeof(PlaceFloorPlanViewModel); }
        }

        void IDragable.Remove(object data) {
        }

        void IDragable.TouchLeave(object pObject) {
            wDisplayScale = 1;
        }

        void IDragable.Drag(object pObject) {
        }

        Type IDropable.DataType {
            get { return typeof(FloorPlanDragDropModel); }
        }

        /// <summary>
        /// Drop data into this OrgElementViewModel
        /// </summary>
        void IDropable.Drop(object data, int index) {
        }

        void IDropable.DropEnter(object pObject) {
            wDisplayScale = 2;
        }

        void IDropable.DropLeave(object pObject) {
            wDisplayScale = 1;
        }

        void IDropable.TouchDown(object pObject) {
            //Ellipse _ellipse = pObject as Ellipse;

            //if (_ellipse != null) {
            //    _ellipse.Fill = new SolidColorBrush(Colors.Red);
            //}

            //wDisplayScale = 1;
        }

        void IDropable.TouchUp(object pObject) {
            //wDisplayScale = 1;

            //Ellipse _ellipse = pObject as Ellipse;

            //if (_ellipse != null) {                
            //    _ellipse.Fill = new SolidColorBrush(Colors.Transparent);
            //}
        }
    }
}