using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class BirthdayReportViewModel : MvvmObserver {
        private IVIPRepository __repository;

        // 跟進部門權限
        private string FollowDept { get; }

        // 報表類型
        public ReadOnlyCollection<Option> ReportTypeLst { get; }

        // 匯出報表類型
        private string __reportType;
        public string ReportType {
            get { return __reportType; }
            set { this.SetValue(ref __reportType, value); }
        }

        // 匯出邊個月嘅報表（年、月有效，日冇效）
        private DateTime? __birthdayMonth;
        public DateTime? BirthdayMonth {
            get { return __birthdayMonth; }
            set { this.SetValue(ref __birthdayMonth, value); }
        }

        // 允許匯出報表
        public bool IsExportEnabled => this.CheckCommand_Enable(CommandLst.ExportCommand);

        #region ICOMMAND
        public ICommand ExportBirthdayRptCommand => this.Binding_RelayCommand(CommandLst.ExportCommand);
        #endregion

        #region CONSTRUCTOR
        public BirthdayReportViewModel() {
            __repository = new VIPRepository();

            this.BirthdayMonth = DateTime.Today;
            this.ReportTypeLst = OptionLst.LoadBirthdayReportType();
            this.ReportType = ReportTypeLst[0].Key;
            this.FollowDept = string.Join(",", LoginInfo.RoleFunctionList.Where(item => item.wFunctionCd == this.FunctionCd && item.wStatus == 'A' && (item.wActionType == "MDFOLLOW" || item.wActionType == "VIPFOLLOW")).Select(item => item.wActionType.Replace("FOLLOW", "")));
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = "VIPBIRTHDAY";

            base.Set_ViewModel();
        }

        public override bool Before_ExportCommand() {
            if (string.IsNullOrWhiteSpace(ReportType)) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtBirthdayReportType));

                return false;
            }

            if (!this.BirthdayMonth.HasValue) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtBirthdayYearMth));

                return false;
            }

            // 沒有跟進權限
            if (string.IsNullOrWhiteSpace(this.FollowDept))
                return false;

            return base.Before_ExportCommand();
        }

        public override void Run_ExportCommand() {
            if (!string.IsNullOrWhiteSpace(this.FollowDept))
                this.ExportBirthdayReport(this.ReportType, this.BirthdayMonth.Value, this.FollowDept);
        }
        #endregion

        // 匯出權限 + 跟進權限
        public void ExportBirthdayReport() {
            if (!this.IsExportEnabled || string.IsNullOrWhiteSpace(this.FollowDept)) {
                ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED);
            }
        }

        private async void ExportBirthdayReport(string pReportName, DateTime pBirthdayMonth, string pDeptFollow) {
            try {
                this.IsBusy = true;

                var _rt = new GetBirthdayReportRt {
                    pReportName = pReportName,
                    pBirthdayMonth = pBirthdayMonth,
                    pDeptFollow = pDeptFollow,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Run(() => __repository.GetBirthdayReport(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.pData?.Length > 0) {
                        Open_Files(_rp.pData, this.FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
    }
}
