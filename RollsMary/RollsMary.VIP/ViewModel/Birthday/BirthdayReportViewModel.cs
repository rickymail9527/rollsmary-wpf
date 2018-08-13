using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Service;
using System;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class BirthdayReportViewModel : MvvmObserver {
        private IVIPRepository __repository;

        // 報表類型
        public ReadOnlyCollection<Option> ReportTypeLst { get; }

        // 匯出報表類型
        private string __exportReportType;
        public string ExportReportType {
            get { return __exportReportType; }
            set { Set(() => ExportReportType, ref __exportReportType, value); }
        }

        private Option __exportReportOption;
        public Option ExportReportOption {
            get { return __exportReportOption; }
            set { this.SetValue(ref __exportReportOption, value); }
        }

        // 匯出邊個月嘅報表（年、月有效，日冇效）
        private DateTime? __birthdayMonth;
        public DateTime? BirthdayMonth {
            get { return __birthdayMonth; }
            set { Set(() => BirthdayMonth, ref __birthdayMonth, value); }
        }

        // 允許匯出報表
        public bool IsExportEnabled => this.CheckCommand_Enable(CommandLst.ExportCommand);

        #region ICOMMAND
        public ICommand BirthdayRptExportCommand => this.Binding_RelayCommand(CommandLst.ExportCommand);
        #endregion

        #region CONSTRUCTOR
        public BirthdayReportViewModel() {
            __repository = new VIPRepository();

            BirthdayMonth = DateTime.Today;
            ExportReportType = "rBirthdayRpt";
            ReportTypeLst = OptionLst.LoadBirthdayReportType();
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = "VIPBIRTHDAY";

            base.Set_ViewModel();
        }

        public override bool Before_ExportCommand() {
            if (string.IsNullOrWhiteSpace(ExportReportType)) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtBirthdayReportType));

                return false;
            }

            if (this.BirthdayMonth == null) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtBirthdayYearMth));

                return false;
            }

            return base.Before_ExportCommand();
        }

        public override void Run_ExportCommand() {
            this.ExportReport();
        }
        #endregion

        public void Export() {
            if (!this.IsExportEnabled) {
                ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED);
            }
        }

        private async void ExportReport() {
            try {
                this.IsBusy = true;

                var taskKey = Variable.Get_IncrementTaskKey("Report");
                var _param = string.Format("pReport={0}&pYear={1}&pMonth={2}", ExportReportType, BirthdayMonth.Value.Year, BirthdayMonth.Value.Month);

                SetTaskInProgress(true, "Excel", taskKey, this.ExportReportOption.Title, true, null, "", "", null);

                var _rp = await __repository.GenAccessToken(_param);
                if (_rp?.msg == "OK") {
                    var _erp = await Task.Run(() => __repository.GetBirthdayReport(new VIPService.GetBirthdayReportRt { wReportToken = _rp.bToken }));
                    if (_erp?.msg == "OK") {
                        if (_erp.pData?.Length > 0) {
                            Open_Files(_erp.pData, base.FunctionCd, ExportFileType.EXCEL, 0);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        if (_erp != null)
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _erp.msg + _erp.msgInfo);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg + _rp.msgInfo);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
    }
}
