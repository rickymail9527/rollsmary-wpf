using System;
using System.Collections.ObjectModel;

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;

using RollsMary.Report.Helpers;
using RollsMary.Share;
using RollsMary.Share.Resources;

namespace RollsMary.Report.ViewModel {
    public class OperateCompWinLossReportViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        #region private properties
        private DateTime? __beginCreateDate;
        private DateTime? __endCreateDate;
        private long __operateCompRID;
        private string __settleStatus;
        private string __agentCodeIn;
        #endregion private properties

        //Constructor
        public OperateCompWinLossReportViewModel() {
            try {
                ExportCommand = new RelayCommand(OnExportCommand);
                PrintCommand = new RelayCommand(OnPrintCommand);
                ResetCommand = new RelayCommand(OnResetCommand);
            }
            catch (Exception _ex) {
                throw;
            }
        }

        #region commands

        public RelayCommand PrintCommand { get; set; }
        public RelayCommand ResetCommand { get; set; }
        public RelayCommand ExportCommand { get; set; }

        #endregion

        #region getters and setters

        public DateTime? BeginCreateDate {
            get { return __beginCreateDate; }
            set {
                if (!ReferenceEquals(__beginCreateDate, value)) {
                    __beginCreateDate = value;
                    RaisePropertyChanged("BeginCreateDate");
                }
            }
        }

        public DateTime? EndCreateDate {
            get { return __endCreateDate; }
            set {
                if (!ReferenceEquals(__endCreateDate, value)) {
                    __endCreateDate = value;
                    RaisePropertyChanged("EndCreateDate");
                }
            }
        }

        public long OperateCompRID {
            get { return __operateCompRID; }
            set {
                if (!ReferenceEquals(__operateCompRID, value)) {
                    __operateCompRID = value;
                    RaisePropertyChanged("OperateCompRID");
                }
            }
        }

        public string SettleStatus {
            get { return __settleStatus; }
            set {
                if (!ReferenceEquals(__settleStatus, value)) {
                    __settleStatus = value;
                    RaisePropertyChanged("SettleStatus");
                }
            }
        }

        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set {
                if (!ReferenceEquals(__agentCodeIn, value)) {
                    __agentCodeIn = value;
                    RaisePropertyChanged("AgentCodeIn");
                }
            }
        }

        #endregion Properties

        #region private functions

        private void OnExportCommand() {
            try {
                if (BeginCreateDate == null || EndCreateDate == null) {
                    ShowMessage(Share.Global.DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.txtDateRange);
                    return;
                }
                string _showType = (SettleStatus == "OutStanding") ? "O" : "S";
                string strExtend = string.Format("pReport={0}&pOperateCompRID={1}&pAgentCodeIn={2}&pFDate={3}&pTDate={4}&pType={5}&pShowType={6}",
                    "rOperateCompWLReport", OperateCompRID, AgentCodeIn, Utils.DateTimeToString(BeginCreateDate), Utils.DateTimeToString(EndCreateDate), "COMP", _showType);
                Report.Helpers.RepPrintExport.Call_ExcelExport(strExtend);
            }
            catch (Exception _ex) {
                throw;
            }

        }

        private void OnPrintCommand() {
            try {
                try {
                    if (BeginCreateDate == null || EndCreateDate == null) {
                        ShowMessage(Share.Global.DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.txtDateRange);
                        return;
                    }
                    string _showType = (SettleStatus == "OutStanding") ? "O" : "S";
                    string strExtend = string.Format("pReport={0}&pOperateCompRID={1}&pAgentCodeIn={2}&pFDate={3}&pTDate={4}&pType={5}&pShowType={6}",
                        "rOperateCompWLReport", OperateCompRID, AgentCodeIn, Utils.DateTimeToString(BeginCreateDate), Utils.DateTimeToString(EndCreateDate), "COMP", _showType);
                    //Report.Tools.Pdf.Call_ExcelExport(strExtend);
                }
                catch (Exception _ex) {
                    throw;
                }
            }
            catch (Exception _ex) { throw; }
        }

        private void OnResetCommand() {
            try {
                BeginCreateDate = null;
                EndCreateDate = null;
                OperateCompRID = 0;
                SettleStatus = "OutStanding";
                AgentCodeIn = string.Empty;
            }
            catch (Exception _ex) { throw; }
        }

        #endregion private fucntions
    }
}
