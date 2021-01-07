using System;
using System.Collections.ObjectModel;

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;

using RollsMary.Report.Tools;
using RollsMary.Share;

namespace RollsMary.Report.ViewModel.Operate {
    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class CustWinLossReportViewModel : ViewModelBase {       
        #region private properties
        private DateTime? __beginCreateDate;
        private DateTime? __endCreateDate;
        private string __showType;
        private bool __showCompWinLoss;
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor
        public CustWinLossReportViewModel() {
            try {
                //Test
                OnExportCommand();
            }
            catch (Exception ex) {
                throw ex;
            }
        }

        #region commands
        public RelayCommand PrintCommand { get; set; }
        public RelayCommand ExportCommand { get; set; }

        public RelayCommand ResetCommand { get; set; }
        #endregion commands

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

        public string ShowType {
            get { return __showType; }
            set {
                if (!ReferenceEquals(__showType, value)) {
                    __showType = value;
                    RaisePropertyChanged("ShowType");
                }
            }
        }

        public bool ShowCompWinLoss {
            get { return __showCompWinLoss; }
            set {
                if (!ReferenceEquals(__showCompWinLoss, value)) {
                    __showCompWinLoss = value;
                    RaisePropertyChanged("ShowCompWinLoss");
                }
            }
        }
        #endregion getters and setters

        #region public functions
        #endregion public functions

        #region private functions

        private void OnExportCommand() {
            try {
                int _compNo = 0;
                if (BeginCreateDate == null || EndCreateDate == null) {
                    return;
                }
                string _agentCodeIn = "1000010180";
                string _introduceMode = "";

                //Test data                
                //pCompMainNo=10&pReport=rOperateCustWLReport&pCompNo=0&pAgentCodeIn=&pFDate=2014-09-30 00:00:00&pTDate=2014-10-30 23:59:59&pShowCompWinLoss=N&pShowType=O&pIntroduceMode=0&pOperateCompRID=0&pIncludeInfo=所有

                string _name = "";
                string strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pFDate={3}&pTDate={4}&pShowCompWinLoss={5}&pShowType={6}&pIntroduceMode={7}&pOperateCompRID={8}&pIncludeInfo={9}",
                                  "rOperateCustWLReport"
                                  //Test Data
                                  ,"10"
                                  ,"1000010180"
                                  ,"2014-09-30 00:00:00"
                                  ,"2014-10-30 23:59:59"
                                  ,"N"
                                  ,"O"
                                  ,"0"
                                  ,"0"
                                  ,"所有");
                                  //Original Data
                                  //,_compNo
                                  //,_agentCodeIn
                                  //,Utils.DateTimeStringConvertion.DateTimeToString(BeginCreateDate)
                                  //,Utils.DateTimeStringConvertion.DateTimeToString(EndCreateDate)
                                  //,__showCompWinLoss
                                  //,__showType
                                  //,_introduceMode
                                  //,"0"
                                  //,_name);

                Report.Tools.Excel.Call_ExcelExport(strExtend);
            }
            catch (Exception _ex) {
                throw (_ex);
            }
        }
        #endregion private functions
        
    }
}