using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public abstract class DeptRoomBase : MvvmObserver {
        // 是否可以顯示Busy View
        private bool __showBusyCtrl = true;
        public virtual bool ShowBusyCtrl {
            get { return __showBusyCtrl; }
            set { this.SetValue(ref __showBusyCtrl, value); }
        }

        // 2019-03-06： 刪掉Response的權限，全部用Request的權限
        // 一個頁面分開了幾個模塊，所以此處定義一個static property方便其他模塊取用
        public static string wFunctionCd { get; set; }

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

        // 中央訂房部可以走哂流程的部門（多個部門用 “,” 隔開）
        //private static string __workflowDept;
        //public string WorkflowDept {
        //    get {
        //        if (__workflowDept == null && this.LoginDept == "CS_ROOM") {
        //            __workflowDept = string.Join(",", WorkflowDeptLst);
        //        }

        //        return __workflowDept ?? (__workflowDept = string.Empty);
        //    }
        //}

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

        // 是否顯示Action Log Button
        private static bool __isActionLogVisible;
        public bool IsActionLogVisible {
            get { return __isActionLogVisible; }
            set { this.SetValue(ref __isActionLogVisible, value); }
        }

        //是否顯示分配率
        private static bool __isFollowSummaryVisible;
        public bool IsFollowSummaryVisible {
            get { return __isFollowSummaryVisible; }
            set { this.SetValue(ref __isFollowSummaryVisible, value); }
        }

        private static bool __isRoomAllotmentConnectVisible;
        public bool IsRoomAllotmentConnectEnable {
            get { return __isRoomAllotmentConnectVisible; }
            set { this.SetValue(ref __isRoomAllotmentConnectVisible, value); }
        }


        // 允許添加訂房（同時勾選新增、保存權限）
        public bool IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand) && this.CheckCommand_Enable(CommandLst.SaveCommand);
        // 允許保存訂房
        public bool IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand);
        // 允許刪除訂房
        public bool IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand);
        // 允許勾選模擬
        public bool IsTestModeEnabled => LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "TEST");
        // 允許切換部門狀態：需求申請/客人自訂
        public bool IsResetDeptStatusEnabled => LoginInfo.RoleFunctionList.Any(item => item.wFunctionCd == wFunctionCd && item.wActionType == "RESETDEPTSTATUS");

        // 保存訂房
        public ICommand SaveCommand => this.Binding_RelayCommand(CommandLst.SaveCommand);

        // 刪除訂房
        public ICommand DeleteCommand => this.Binding_RelayCommand(CommandLst.DelCommand);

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

        public override void Cleanup() {
            __loginDept = null;
            __workflowDept = null;

            base.Cleanup();
        }
    }
}
