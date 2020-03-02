using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Reflection;
using System.Windows.Media;

namespace CRM.Booking.Model {
    public sealed class RoomRequestModel<T> : MvvmObserver where T : class, new() {
        private readonly GetDeptRoomEventLstResult[] __eventLst;

        public RoomRequestModel(string applyDept, string reqDept, string followedDept, long eventRid, List<GetDeptRoomEventLstResult> eventLst) {
            this.ApplyDeptCd = applyDept;
            this.RequestDeptCd = reqDept;
            this.FollowedDeptCd = followedDept;
            this.EventRid = eventRid;
            this.__eventLst = eventLst?.ToArray();

            // 2019-02-23：OP#25033，跟進部門只能為房務部，跟進人默認為空
            // this.FollowedDeptCd = new[] { "DEVELOP", "ROOM", "HOUSEKEEPER" }.Contains(LoginInfo.wDept) ? LoginInfo.wDept : "DEVELOP";
            // this.FollowedStaffRid = LoginInfo.wUserRid;

            this.ApplyStaffRid = LoginInfo.wUserRid;
        }

        static RoomRequestModel() {
            // 酒店
            __hotelLst = new ReadOnlyObservableCollection<Option>(Helper.OptionLst.HotelLst.Get(null, false));

            // 要求人
            __applyStaffLst = new ReadOnlyObservableCollection<Option>(DeptRoomStaffLst.Get(RequestRoomDeptLst.Get(true).Select(item => item.Key).ToArray()));

            // 跟進人
            // 跟進人只能是房務部（IsEnabled=true）, 市場部、VIP部（IsEnabled = false），凈喺為佐舊數據Load出來可以正常顯示，但喺界面唔比User揀到呢D人）
            //********************************************************
            var _csStaffLst = DeptRoomStaffLst.Get("ROOM");
            var _mdStaffLst = DeptRoomStaffLst.Get("DEVELOP").Foreach(item => item.IsEnabled = false);
            var _vipStaffLst = DeptRoomStaffLst.Get("HOUSEKEEPER").Foreach(item => item.IsEnabled = false);

            var _staffLst = new ObservableCollection<Option>();
            _staffLst.AddRange(_csStaffLst);
            _staffLst.AddRange(_mdStaffLst);
            _staffLst.AddRange(_vipStaffLst);

            __followedStaffLst = new ReadOnlyObservableCollection<Option>(_staffLst);
            //********************************************************
        }

        // Save Session，每次Update都要把上一次Get到的GUID回傳到DB
        [JsonIgnore]
        public Guid GUID { get; set; }

        private bool __isEditabled = true;
        [JsonIgnore]
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        [JsonIgnore]
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        private bool __isLoaded;
        [JsonIgnore]
        public bool IsLoaded {
            get { return __isLoaded; }
            set { this.SetValue(ref __isLoaded, value); }
        }

        private bool __isBusy;
        [JsonIgnore]
        public bool IsBusy {
            get { return __isBusy; }
            set { this.SetValue(ref __isBusy, value); }
        }

        private bool __isExpanded;
        [JsonIgnore]
        public bool IsExpanded {
            get { return __isExpanded; }
            set {
                this.SetValue(ref __isExpanded, value);

                // 反射方式給Room Response設置Room Request IsResponseVisible
                this.SetRoomResponse("IsResponseVisible", value);
            }
        }

        // 新建未處理記錄
        private bool __isNewRequest = true;
        public bool IsNewRequest {
            get { return __isNewRequest; }
            set { this.SetValue(ref __isNewRequest, value); }
        }

        // 是否申請取消
        private bool __isCancel;
        public bool IsCancel {
            get { return __isCancel; }
            set { this.SetValue(ref __isCancel, value); }
        }

        // 正在撥號呼叫
        private bool __isCalling;
        [JsonIgnore]
        public bool IsCalling {
            get { return __isCalling; }
            set { this.SetValue(ref __isCalling, value); }
        }

        // 模擬
        private bool __isTestMode = false;
        public bool IsTestMode {
            get { return __isTestMode; }
            set { this.SetValue(ref __isTestMode, value); }
        }

        private long __rowId;
        public long RowId {
            get { return __rowId; }
            set {
                if (__rowId != value) {
                    this.SetValue(ref __rowId, value);

                    // 反射方式給Room Response設置Room Request RowId
                    this.SetRoomResponse("DeptRequestRoomRid", value);
                }
            }
        }

        // 需求編號
        private string __requestNo;
        public string RequestNo {
            get { return __requestNo; }
            set {
                if (__requestNo != value) {
                    this.SetValue(ref __requestNo, value);

                    this.SetRoomResponse(nameof(RequestNo), value);
                }
            }
        }

        // 特別事件類型（優先/節日/一般）
        private string __eventType;
        [JsonIgnore]
        public string EventType {
            get { return __eventType; }
            set { this.SetValue(ref __eventType, value); }
        }

        // 特別事件
        private long __eventRid;
        public long EventRid {
            get { return __eventRid; }
            set {
                if (__eventRid != value) {
                    __eventRid = value;
                    // 反射方式給Room Response設置AgentCodeIn
                    this.SetRoomResponse(nameof(EventRid), value);
                }
            }
        }

        // 要求部門
        private string __requestDeptCd;
        public string RequestDeptCd {
            get { return __requestDeptCd.IsNull("DEVELOP"); }
            private set {
                this.SetValue(ref __requestDeptCd, value);
                // 反射方式給Room RequestDeptCd
                this.SetRoomResponse(nameof(RequestDeptCd), value);
            }
        }

        // 戶口編號
        private string __agentCodeIn;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtAgentCodeInTitle))]
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set {
                if (__agentCodeIn != value) {
                    this.SetValue(ref __agentCodeIn, value);

                    // 反射方式給Room Response設置AgentCodeIn
                    this.SetRoomResponse(nameof(AgentCodeIn), value);
                }
            }
        }

        // 戶口編碼
        private string __agentCode_Display;
        [JsonIgnore]
        public string AgentCode_Display {
            get { return __agentCode_Display; }
            set { this.SetValue(ref __agentCode_Display, value); }
        }

        // 戶口名稱
        private string __agentCName;
        [JsonIgnore]
        public string AgentCName {
            get { return __agentCName; }
            set { this.SetValue(ref __agentCName, value); }
        }

        // 戶口身份
        private string __agentIdentity;
        [JsonIgnore]
        public string AgentIdentity {
            get { return __agentIdentity; }
            set { this.SetValue(ref __agentIdentity, value); }
        }

        // 戶口星級
        private string __agentLevel;
        [JsonIgnore]
        public string AgentLevel {
            get { return __agentLevel; }
            set { this.SetValue(ref __agentLevel, value); }
        }

        // 是否加載過肖像原圖，如果加載過不再加載
        [JsonIgnore]
        public bool IsOrgPortraitLoaded { get; set; }

        // 戶口肖像（縮略）
        private ImageSource __agentPortrait;
        [JsonIgnore]
        public ImageSource AgentPortrait {
            get { return __agentPortrait; }
            set { this.SetValue(ref __agentPortrait, value); }
        }

        // 戶口肖像
        private ImageSource __agentOrgPortrait;
        [JsonIgnore]
        public ImageSource AgentOrgPortrait {
            get { return __agentOrgPortrait; }
            set { this.SetValue(ref __agentOrgPortrait, value); }
        }

        // 重視程度
        private int __importantLevel;
        [JsonIgnore]
        public int ImportantLevel {
            get { return __importantLevel; }
            set { this.SetValue(ref __importantLevel, value); }
        }

        private string __importantColor;
        [JsonIgnore]
        public string ImportantColor {
            get { return __importantColor; }
            set { this.SetValue(ref __importantColor, value); }
        }

        // 轉碼數
        private decimal __totalRollingAmt;
        [JsonIgnore]
        public decimal TotalRollingAmt {
            get { return __totalRollingAmt; }
            set { this.SetValue(ref __totalRollingAmt, value); }
        }

        // 戶口當日已訂房數
        private int __totalBookedRoomQty;
        [JsonIgnore]
        public int TotalBookedRoomQty {
            get { return __totalBookedRoomQty; }
            set { this.SetValue(ref __totalBookedRoomQty, value); }
        }

        // 續房
        private bool __isExtRoom;
        [JsonIgnore]
        public bool IsExtRoom {
            get { return __isExtRoom; }
            set { this.SetValue(ref __isExtRoom, value); }
        }

        // 酒店
        private static ReadOnlyObservableCollection<Option> __hotelLst;
        [JsonIgnore]
        public ReadOnlyObservableCollection<Option> HotelLst => __hotelLst;

        // 酒店
        // 酒店不允許為空，如果選擇了空值，用oldvalue替換回去
        private Option __oldSelectedHotel;
        private Option __selectedHotel;
        [JsonIgnore]
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                if (__selectedHotel != value) {
                    __oldSelectedHotel = value ?? __oldSelectedHotel;
                    __selectedHotel = value;
                    this.HotelRid = value?.KeyID;
                    this.HotelName = value?.Title;

                    this.NotifyPropertyChanged(nameof(SelectedHotel));
                }
            }
        }

        // 酒店
        private long? __hotelRid;
        [Required(ErrorMessage = nameof(Lang.txtHotelNameTitle))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtHotelNameTitle))]
        public long? HotelRid {
            get { return __hotelRid; }
            set {
                if (__hotelRid != value) {
                    this.SetValue(ref __hotelRid, value);

                    this.SelectedHotel = this.HotelLst?.FirstOrDefault(item => item.KeyID == value);

                    // 反射方式給Room Response設置Hotel RowId
                    this.SetRoomResponse(nameof(HotelRid), value);
                }
            }
        }

        // 酒店(排序)
        private string __hotelName;
        [JsonIgnore]
        public string HotelName {
            get { return __hotelName; }
            private set { this.SetValue(ref __hotelName, value); }
        }

        // 房間總數（值不能小於等於0）
        [JsonIgnore]
        [Range(1, int.MaxValue, ErrorMessage = nameof(Lang.txtTotalRoomTitle))]
        public int TotalRoomQty => this.BigBedRoomQty + this.DoubleBedRoomQty + this.SuiteRoom1Qty + this.SuiteRoom2Qty + this.SuiteRoom3Qty;

        // 大床房數量
        private int __bigBedRoomQty;
        public int BigBedRoomQty {
            get { return __bigBedRoomQty; }
            set {
                if (this.SetValue(ref __bigBedRoomQty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 雙床房數量
        private int __doubleBedRoomQty;
        public int DoubleBedRoomQty {
            get { return __doubleBedRoomQty; }
            set {
                if (this.SetValue(ref __doubleBedRoomQty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 套房1數量
        private int __suiteRoom1Qty;
        public int SuiteRoom1Qty {
            get { return __suiteRoom1Qty; }
            set {
                if (this.SetValue(ref __suiteRoom1Qty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 套房2數量
        private int __suiteRoom2Qty;
        public int SuiteRoom2Qty {
            get { return __suiteRoom2Qty; }
            set {
                if (this.SetValue(ref __suiteRoom2Qty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 套房3數量
        private int __suiteRoom3Qty;
        public int SuiteRoom3Qty {
            get { return __suiteRoom3Qty; }
            set {
                if (this.SetValue(ref __suiteRoom3Qty, value))
                    this.NotifyPropertyChanged(nameof(this.TotalRoomQty));
            }
        }

        // 入住天數
        [JsonIgnore]
        public int DateOffset => this.CheckInDate == null || this.CheckOutDate == null ? 0 : (int)this.CheckOutDate.Value.Subtract(this.CheckInDate.Value).TotalDays;

        // 入住日期
        private DateTime? __checkInDate = DateTime.Now.Date;
        [Required(ErrorMessage = nameof(Lang.txtCheckInDateTitle))]
        public DateTime? CheckInDate {
            get { return __checkInDate?.Date; }
            set {
                if (__checkInDate != value) {
                    this.SetValue(ref __checkInDate, value?.Date);
                    this.NotifyPropertyChanged(nameof(DateOffset));

                    this.SetRoomResponse(nameof(CheckInDate), value);

                    if (!value.HasValue) { // 如果入住日期為空，退房日期也為空
                        this.CheckOutDate = null;
                    } else if (!this.CheckOutDate.HasValue) { // 如果入住日期有值，退房日期為空，退房日期 = 入住日期 + 1
                        this.CheckOutDate = value.Value.AddDays(1);
                    } else if (value.Value.Date >= this.CheckOutDate.Value) { // 如果入住日期有值，退房日期有值，且入住日期 >= 退房日期，退房日期 = 入住日期 + 1
                        this.CheckOutDate = value.Value.AddDays(1);
                    }
                }

                this.SetEvent();
            }
        }

        // 退房日期
        private DateTime? __checkOutDate = DateTime.Now.Date.AddDays(1);
        [Required(ErrorMessage = nameof(Lang.txtCheckOutDateTitle))]
        public DateTime? CheckOutDate {
            get { return __checkOutDate?.Date; }
            set {
                if (__checkOutDate != value) {
                    this.SetValue(ref __checkOutDate, value?.Date);
                    this.NotifyPropertyChanged(nameof(DateOffset));

                    this.SetRoomResponse(nameof(CheckOutDate), value);

                    if (!value.HasValue) { // 如果退房日期沒有值，

                    } else if (!this.CheckInDate.HasValue) { // 如果退房日期有值，入住日期為空， 入住日期 = 退房日期 - 1
                        this.CheckInDate = value.Value.AddDays(-1);
                    } else if (value.Value.Date <= this.CheckInDate.Value) { // 如果退房日期有值， 入住日期有值，且退房日期 <= 入住日期， 入住日期 = 退房日期 - 1
                        this.CheckInDate = value.Value.AddDays(-1);
                    }
                }

                this.SetEvent();
            }
        }

        // 備註
        private string __remark;
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        // 跟進部門
        private string __followedDeptCd;
        public string FollowedDeptCd {
            get { return __followedDeptCd; }
            private set {
                if (__followedDeptCd != value) {
                    this.SetValue(ref __followedDeptCd, value);

                    // 2019-02-23：OP#25033，跟進部門只能為房務部，跟進人默認為空
                    // this.FollowedStaffLst = DeptRoomStaffLst.Get(value);

                    this.FollowedStaff = null;
                    this.__oldFollowedStaff = null;
                }
            }
        }

        // 跟進人
        private static ReadOnlyObservableCollection<Option> __followedStaffLst;
        [JsonIgnore]
        public ReadOnlyObservableCollection<Option> FollowedStaffLst => __followedStaffLst;

        // 跟進人
        private Option __oldFollowedStaff;
        private Option __followedStaff;
        [JsonIgnore]
        public Option FollowedStaff {
            get { return __followedStaff; }
            set {
                if (__followedStaff != value) {
                    __oldFollowedStaff = value != null ? value : __oldFollowedStaff;
                    this.SetValue(ref __followedStaff, value);
                    //this.FollowedStaffRid = value?.KeyID;
                    this.__followedStaffRid = value?.KeyID;
                    this.FollowedStaffName = value?.Title;
                }
            }
        }

        // 跟進人（MD、VIP、SC_ROOM 允許為空，CS_ROOM不允許為空）
        private long? __followedStaffRid;
        //[Required(ErrorMessage = nameof(Lang.txtFollowStaffTitle))]
        //[Range(0, long.MaxValue, ErrorMessage = nameof(Lang.txtFollowStaffTitle))]
        public long? FollowedStaffRid {
            get { return __followedStaffRid; }
            set {
                if (__followedStaffRid != value) {
                    this.SetValue(ref __followedStaffRid, value);
                    if (value > 0) {
                        this.FollowedStaff = this.FollowedStaffLst?.FirstOrDefault(item => item.KeyID == value);
                        if (this.FollowedStaff == null)
                            __followedStaffRid = null;
                    }
                }

                this.SetRoomResponse(nameof(FollowedStaffRid), value);
            }
        }

        // 跟進人(排序)
        private string __followedStaffName;
        [JsonIgnore]
        public string FollowedStaffName {
            get { return __followedStaffName; }
            private set { this.SetValue(ref __followedStaffName, value); }
        }

        // 跟進人電話
        private string __followedStaffTel;
        [JsonIgnore]
        public string FollowedStaffTel {
            get { return __followedStaffTel; }
            set { this.SetValue(ref __followedStaffTel, value.IsNull(null)); }
        }

        // 跟進人電話區號
        private string __followedStaffTelExt;
        [JsonIgnore]
        public string FollowedStaffTelExt {
            get { return __followedStaffTelExt; }
            set { this.SetValue(ref __followedStaffTelExt, value.IsNull(null)); }
        }

        // 跟進人電話國家
        private string __followedStaffTelCountryCd;
        [JsonIgnore]
        public string FollowedStaffTelCountryCd {
            get { return __followedStaffTelCountryCd; }
            set { this.SetValue(ref __followedStaffTelCountryCd, value.IsNull(null)); }
        }

        // 要求部門
        private string __applyDeptCd;
        public string ApplyDeptCd {
            get { return __applyDeptCd; }
            set {
                this.SetValue(ref __applyDeptCd, value);
                // 反射方式給Room Response設置AgentCodeIn
                this.SetRoomResponse(nameof(ApplyDeptCd), value);
            }
        }

        // 要求人
        private static ReadOnlyObservableCollection<Option> __applyStaffLst;
        [JsonIgnore]
        public ReadOnlyObservableCollection<Option> ApplyStaffLst => __applyStaffLst;

        // 要求人
        private Option __oldApplyStaff;
        private Option __applyStaff;
        [JsonIgnore]
        public Option ApplyStaff {
            get { return __applyStaff; }
            set {
                if (__applyStaff != value) {
                    __oldApplyStaff = value != null ? value : __oldApplyStaff;
                    this.SetValue(ref __applyStaff, value);
                    this.ApplyStaffRid = value?.KeyID;
                    this.ApplyStaffName = value?.Title;
                }
            }
        }

        // 要求人
        private long? __applyStaffRid;
        [Required(ErrorMessage = nameof(Lang.txtApplyStaffTitle))]
        [Range(1, long.MaxValue, ErrorMessage = nameof(Lang.txtApplyStaffTitle))]
        public long? ApplyStaffRid {
            get { return __applyStaffRid; }
            set {
                if (__applyStaffRid != value) {
                    this.SetValue(ref __applyStaffRid, value);
                    if (value > 0) {
                        this.ApplyStaff = this.ApplyStaffLst?.FirstOrDefault(item => item.KeyID == value);
                        if (this.ApplyStaff == null)
                            __followedStaffRid = null;
                    }
                }

                this.SetEvent();
                this.SetRoomResponse(nameof(ApplyStaffRid), value);
            }
        }

        // 要求人(排序)
        private string __applyStaffName;
        [JsonIgnore]
        public string ApplyStaffName {
            get { return __applyStaffName; }
            private set { this.SetValue(ref __applyStaffName, value); }
        }

        // 要求人電話
        private string __applyStaffTel;
        [JsonIgnore]
        public string ApplyStaffTel {
            get { return __applyStaffTel; }
            set { this.SetValue(ref __applyStaffTel, value.IsNull(null)); }
        }

        // 要求人電話區號
        private string __applyStaffTelExt;
        [JsonIgnore]
        public string ApplyStaffTelExt {
            get { return __applyStaffTelExt; }
            set { this.SetValue(ref __applyStaffTelExt, value.IsNull(null)); }
        }

        // 要求人電話國家
        private string __applyStaffTelCountryCd;
        [JsonIgnore]
        public string ApplyStaffTelCountryCd {
            get { return __applyStaffTelCountryCd; }
            set { this.SetValue(ref __applyStaffTelCountryCd, value.IsNull(null)); }
        }

        // 由Room Response計算得到
        private string __requestStatus;
        [JsonIgnore]
        public string RequestStatus {
            get { return __requestStatus; }
            set { this.SetValue(ref __requestStatus, value); }
        }

        // 由Room Response計算得到
        private int __requestRoomQty;
        [JsonIgnore]
        public int RequestRoomQty {
            get { return __requestRoomQty; }
            set { this.SetValue(ref __requestRoomQty, value); }
        }

        // 由Room Response計算得到
        private int __unCompletedRoomQty;
        [JsonIgnore]
        public int UnCompletedRoomQty {
            get { return __unCompletedRoomQty; }
            set { this.SetValue(ref __unCompletedRoomQty, value); }
        }

        // 由Room Response計算得到
        private int __cancelledRoomQty;
        [JsonIgnore]
        public int CancelledRoomQty {
            get { return __cancelledRoomQty; }
            set { this.SetValue(ref __cancelledRoomQty, value); }
        }

        // 由Room Response計算得到
        private int __completedNotReqRoomQty;
        [JsonIgnore]
        public int CompletedNotReqRoomQty {
            get { return __completedNotReqRoomQty; }
            set { this.SetValue(ref __completedNotReqRoomQty, value); }
        }

        // 由Room Response計算得到
        private int __completedReqRoomQty;
        [JsonIgnore]
        public int CompletedReqRoomQty {
            get { return __completedReqRoomQty; }
            set { this.SetValue(ref __completedReqRoomQty, value); }
        }

        // 由Room Response計算得到
        private int __completedRoomQty;
        [JsonIgnore]
        public int CompletedRoomQty {
            get { return __completedRoomQty; }
            set { this.SetValue(ref __completedRoomQty, value); }
        }

        // 同一戶口處理中的大單總數
        private int __agentReqRoomQty;
        [JsonIgnore]
        public int AgentReqRoomQty {
            get { return __agentReqRoomQty; }
            set { this.SetValue(ref __agentReqRoomQty, value); }
        }

        // 創建人
        [JsonIgnore]
        public long CrtByRid { get; set; }
        // 排序
        private string __crtByCName;
        [JsonIgnore]
        public string CrtByCName {
            get { return __crtByCName; }
            set { this.SetValue(ref __crtByCName, value); }
        }

        private string __crtByEName;
        [JsonIgnore]
        public string CrtByEName {
            get { return __crtByEName; }
            set { this.SetValue(ref __crtByEName, value); }
        }

        // 創建時間
        private DateTime __crtDt = DateTime.Now;
        [JsonIgnore]
        public DateTime CrtDt {
            get { return __crtDt; }
            set { this.SetValue(ref __crtDt, value); }
        }

        // 經手人（最後修改）
        [JsonIgnore]
        public long UpdByRid { get; set; }
        // 排序
        private string __updByCName;
        [JsonIgnore]
        public string UpdByCName {
            get { return __updByCName; }
            set { this.SetValue(ref __updByCName, value); }
        }

        private string __updByEName;
        [JsonIgnore]
        public string UpdByEName {
            get { return __updByEName; }
            set { this.SetValue(ref __updByEName, value); }
        }

        // 修改時間
        private DateTime __updDt = DateTime.Now;
        [JsonIgnore]
        public DateTime UpdDt {
            get { return __updDt; }
            set { this.SetValue(ref __updDt, value); }
        }

        // 記錄狀態（A/T）
        public string Status { get; set; } = "A";

        // 酒店房間詳細資料
        private T __roomResponse;
        [JsonIgnore]
        public T RoomResponse {
            get { return __roomResponse ?? (__roomResponse = new T()); }
        }

        /// <summary>
        /// 反射方式更新RoomResponse屬性
        /// </summary>
        /// <typeparam name="TValue">屬性類型</typeparam>
        /// <param name="propertyName">屬性名稱</param>
        /// <param name="value">屬性值</param>
        private void SetRoomResponse<TValue>(string propertyName, TValue value) {
            var property = typeof(T).GetProperty(propertyName, BindingFlags.Instance | BindingFlags.Public | BindingFlags.SetProperty);
            if (property?.CanWrite == true && property.PropertyType == typeof(TValue)) {
                property.SetValue(this.RoomResponse, value);
            }
        }

        private void SetEvent() {
            if (this.IsEdit) {
                var _event = default(GetDeptRoomEventLstResult);
                if ((RequestNo == null || !RequestNo.StartsWith("T"))) {
                    _event = this.__eventLst.FirstOrDefault(@event =>
                           (@event.wStartDate <= this.CheckInDate && this.CheckInDate <= @event.wEndDate)
                        || (@event.wStartDate < this.CheckOutDate && this.CheckOutDate <= @event.wEndDate)
                        || (this.CheckInDate <= @event.wStartDate && @event.wStartDate < this.CheckOutDate)
                        || (this.CheckInDate <= @event.wEndDate && @event.wEndDate <= this.CheckOutDate)
                    );
                }

                this.EventRid = _event?.RowID ?? 0;
                var applyStaffDept = DeptRoomStaffLst.GetUsrDept(this.ApplyStaffRid.GetValueOrDefault());
                // default模擬為Tick: 優先 = VIP部門 + 在特別事件預訂日期
                this.IsTestMode = applyStaffDept == "HOUSEKEEPER" && this.EventRid > 0 && (_event.wBookingEndDate == null || _event.wBookingEndDate.Value.Date >= DateTime.Today);
            }
        }

        #region AutoCompleteTextBox Events（當輸入的數據在集合中找不到時，自動怕得上一次輸入的數據）
        public void SelectedHotelChanged(string text) {
            if (this.SelectedHotel == null) {
                var _hotel = string.IsNullOrWhiteSpace(text) ? null : this.HotelLst?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotel = _hotel ?? this.__oldSelectedHotel;
            }
        }

        public void SelectedFollowedStaffChanged(string text) {
            if (this.FollowedStaff == null) {
                var _followedStaff = string.IsNullOrWhiteSpace(text) ? null : this.FollowedStaffLst?.FirstOrDefault(item => item.Title.Split('\n').Contains(text) || item.Title == text || item.Key == text);
                this.FollowedStaff = _followedStaff ?? this.__oldFollowedStaff;
            }
        }

        public void SelectedApplyStaffChanged(string text) {
            if (this.ApplyStaff == null) {
                var _applyStaff = string.IsNullOrWhiteSpace(text) ? null : this.FollowedStaffLst?.FirstOrDefault(item => item.Title.Split('\n').Contains(text) || item.Title == text || item.Key == text);
                this.ApplyStaff = _applyStaff ?? this.__oldApplyStaff;
            }
        }
        #endregion
    }
}
