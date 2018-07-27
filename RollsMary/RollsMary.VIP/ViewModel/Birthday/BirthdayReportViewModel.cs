using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class BirthdayReportViewModel : MvvmObserver {
        private IVIPRepository __repository;

        public BirthdayReportViewModel() {
            __repository = new VIPRepository();
        }

        private ObservableCollection<Option> __reportLst;
        public ObservableCollection<Option> ReportLst {
            get { return __reportLst; }
            set { Set(() => ReportLst, ref __reportLst, value); }
        }
        private string __reportKey;
        public string ReportKey {
            get { return __reportKey; }
            set { Set(() => ReportKey, ref __reportKey, value); }
        }
        private DateTime __reportDt;
        public DateTime ReportDt {
            get { return __reportDt; }
            set { Set(() => ReportDt, ref __reportDt, value); }
        }


        public void DownLoadReportView_Loaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }
        private void LoadData() {
            ReportLst = OptionLst.LoadBirthdayReport();

            ReportDt = Convert.ToDateTime(DateTime.Now.Year.ToString() + '-' + DateTime.Now.Month.ToString());

            ReportKey = "rBirthdayRpt";
        }

        public async void DownloadReport() {

            if (!string.IsNullOrEmpty(ReportKey) && ReportDt.Year > 0 && ReportDt.Month > 0) {

                string _rptParam = string.Format("pReport={0}&pYear={1}&pMonth={2}", ReportKey, ReportDt.Year, ReportDt.Month);

                try {
                    GenAccessTokenRp _rp = await __repository.GenAccessToken(_rptParam);
                    if (_rp == null) return;
                    if (_rp.msg == ConstantString.STR_OK) {
                        GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                        if (_grp.msg == "OK") {
                            if (_grp.pData == null || _grp.pData.Length == 0) {
                                ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                                return;
                            }

                            Open_Files(_grp.pData, base.FunctionCd, ExportFileType.EXCEL, 0);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                        }

                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }
    }
}
