using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public abstract class DeptRoomBase : MvvmObserver {
        // 默認地區
        protected readonly string DefaultRegion = "MFM";

        protected readonly IBookingRepository Repository = new BookingRepository();

        // 界面加载完成
        private static bool __isLoaded;
        protected bool IsLoaded => __isLoaded;

        // 2019-03-06： 刪掉Response的權限，全部用Request的權限
        // 一個頁面分開了幾個模塊，所以此處定義一個static property方便其他模塊取用
        protected static string wFunctionCd { get; set; }

        // 向哪個部門申請酒店房間
        private static string __deptCd;
        public string DeptCd {
            get { return __deptCd; }
            set { this.SetValue(ref __deptCd, value, !string.IsNullOrWhiteSpace(value)); }
        }

        // 2019-02-25
        // 登錄部門
        // 需求申請部門 = 登錄者部門
        // MD、VIP、ROOM（ROOM分為：場館服務部（SC_ROOM）、中央訂房部（CS_ROOM），通過權限區分）
        private static string __loginDept;
        public string LoginDept {
            get {
                if (__loginDept == null) {
                    var _dept = LoginInfo.wDept.IsNull(string.Empty);

                    // 如果是房務部，要Check一下權限，確定是哪種部門權限
                    // 是否勾選了“中央訂房部”權限 --> 是，部門=中央訂房部（CS_ROOM）
                    // 是否勾選了“場館服務部”權限 --> 是，部門=場館服務部（SC_ROOM）
                    // 如果同時允勾選了“中央訂房部”、“場館服務部”， --> 部門 = 中央訂房部（CS_ROOM）
                    // 如果兩個都冇勾選，部門=LoginInfo.wDept
                    // 只有勾選了中央訂房部（CS_ROOM）、場館服務部（SC_ROOM），才會顯示WeekCalendar
                    if (_dept == "ROOM") {
                        var _isCSROOM = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == "DEPTREQUESTROOM_ROOM" && item.wActionType == "CSROOM");
                        var _isSCROOM = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == "DEPTREQUESTROOM_ROOM" && item.wActionType == "SCROOM");
                        _dept = _isCSROOM ? "CS_ROOM" : (_isSCROOM ? "SC_ROOM" : _dept);
                    }

                    __loginDept = _dept;
                }

                return __loginDept;
            }
        }

        // 中央訂房部可以走哂流程的部門
        private static List<string> __workflowDept;
        public List<string> WorkflowDept {
            get {
                if (__workflowDept == null && this.LoginDept == "CS_ROOM") {
                    var _isCSROOM = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == "DEPTREQUESTROOM_ROOM" && item.wActionType == "CSROOM");
                    var _isSCROOM = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == "DEPTREQUESTROOM_ROOM" && item.wActionType == "SCROOM");
                    var _isMDROOM = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == "DEPTREQUESTROOM_ROOM" && item.wActionType == "MDROOM");
                    var _isVIPROOM = LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == "DEPTREQUESTROOM_ROOM" && item.wActionType == "VIPROOM");

                    __workflowDept = new[] {
                        _isCSROOM ? "CS_ROOM" : string.Empty,
                        _isSCROOM ? "SC_ROOM" : string.Empty,
                        _isMDROOM ? "DEVELOP" : string.Empty,
                        _isVIPROOM ? "HOUSEKEEPER" : string.Empty
                    }.Where(dept => !string.IsNullOrWhiteSpace(dept)).ToList();
                }

                return __workflowDept ?? (__workflowDept = new List<string>());
            }
        }

        public ReadOnlyCollection<Option> CalendarViewLst { get; } = new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "Calendar", Title = Lang.txtDeptReqRoomCalandarView },
                new Option { Key = "HotelRoom", Title = Lang.txtDeptReqRoomHotelRoomView },
                new Option { Key = "Hotel", Title = Lang.txtDeptReqRoomHotelView}
            }
        );

        private static string __selectedCalendarView;
        public virtual string SelectedCalendarView {
            get { return __selectedCalendarView; }
            set { this.SetValue(ref __selectedCalendarView, value); }
        }

        // 是否顯房額/日曆
        private static bool __isCalendarVisible;
        public bool IsCalendarVisible {
            get { return __isCalendarVisible; }
            set { this.SetValue(ref __isCalendarVisible, value); }
        }

        // 是否顯示酒店房數列表
        private static bool __isWeekCalendarVisible;
        public bool IsWeekCalendarVisible {
            get { return __isWeekCalendarVisible; }
            set { this.SetValue(ref __isWeekCalendarVisible, value); }
        }

        // 是否顯示訂房備註
        private static bool __isDeptRoomLogVisible;
        public bool IsDeptRoomLogVisible {
            get { return __isDeptRoomLogVisible; }
            set { this.SetValue(ref __isDeptRoomLogVisible, value); }
        }

        // 是否顯示分配率
        private static bool __isFollowSummaryVisible;
        public bool IsFollowSummaryVisible {
            get { return __isFollowSummaryVisible; }
            set { this.SetValue(ref __isFollowSummaryVisible, value); }
        }

        // 是否显示每日房间配置跳转
        private static bool __isRoomAllotmentLinkVisible;
        public bool IsRoomAllotmentLinkVisible {
            get { return __isRoomAllotmentLinkVisible; }
            set { this.SetValue(ref __isRoomAllotmentLinkVisible, value); }
        }

        // 是否顯示Action Log Button
        private static bool __isActionLogVisible;
        public bool IsActionLogVisible {
            get { return __isActionLogVisible; }
            set { this.SetValue(ref __isActionLogVisible, value); }
        }

        // 是否顯示服務備註
        private static bool __isServiceRemarkVisible;
        public bool IsServiceRemarkVisible {
            get { return __isServiceRemarkVisible; }
            set { this.SetValue(ref __isServiceRemarkVisible, value); }
        }

        // 保存訂房
        public virtual ICommand SaveCommand => this.Binding_RelayCommand(CommandLst.SaveCommand);
        // 刪除訂房
        public virtual ICommand DeleteCommand => this.Binding_RelayCommand(CommandLst.DelCommand);
        // 是否允許搜索
        public virtual bool IsSearchEnabled => this.CheckCommand_Enable(CommandLst.SearchCommand);
        // 允許添加訂房（同時勾選新增、保存權限）
        public virtual bool IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand) && this.CheckCommand_Enable(CommandLst.SaveCommand);
        // 允許保存訂房
        public virtual bool IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand);
        // 允許刪除訂房
        public virtual bool IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand);
        // 允許勾選模擬
        public virtual bool IsTestModeEnabled => LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "TEST");
        // 允許切換部門狀態：需求申請/客人自訂
        public virtual bool IsResetDeptStatusEnabled => LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "RESETDEPTSTATUS");

        protected void ResetCommand() {
            this.Set_CommandEnable(CommandLst.AddCommand, false, false);
            this.Set_CommandEnable(CommandLst.SaveCommand, false, false);
            this.Set_CommandEnable(CommandLst.DelCommand, false, false);
            this.NotifyPropertyChanged(nameof(this.IsAddEnabled));
            this.NotifyPropertyChanged(nameof(this.IsSaveEnabled));
            this.NotifyPropertyChanged(nameof(this.IsDeleteEnabled));
            this.NotifyPropertyChanged(nameof(this.IsTestModeEnabled));
            this.NotifyPropertyChanged(nameof(this.IsResetDeptStatusEnabled));
        }

        protected virtual void OnLoaded() {
            __isLoaded = true;
        }

        protected virtual void OnUnloaded() {
            base.Cleanup();
        }

        public override void Cleanup() {
            __isLoaded = false;
            __deptCd = null;
            __loginDept = null;
            __workflowDept = null;
            __selectedCalendarView = null;
        }
    }
}
