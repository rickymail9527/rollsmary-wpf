using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.OleDb;
using System.Linq;
using System.Reflection;
using System.Windows.Forms;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class ShiftUserLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftUserLstViewModel>(TypeKey);
        }

        private OthersRepository _repository = new OthersRepository();
        private string __Guid = "";
        private bool isImport = false;

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDSHIFTUSERLST;
            TitleName = Lang.typeSHIFTUSERLST_Core;

            base.Set_ViewModel();
        }
        public override void Preload() {


            FunctionCd = ViewModelCode.MDSHIFTUSERLST;
            wHeaderTitle = Lang.typeSHIFTUSERLST_Core;
            this.TitleName = Lang.typeSHIFTUSERLST_Core;


            //InitSearchPanel(base.MenuFunctionCd == ViewModelCode.OPERATESHIFTUSERLST);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = false,
                        pCompIsShowCurrCode = false
                    });

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.UcList2,
                    //    pSeq = 1,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pUcList_ItemList = OpLocationGrpLst,
                    //    pUcList_ItemListName = Lang.wLocationGrp,
                    //    pUcList_ShowType = UcListShowType.ComboBox
                    //});

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 2,
                        pVisibility = true,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_txtDept,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.UcDateTimePeriodVM.wFmDateTime = LoginInfo.wInputDate;
                    _spvm.UcDateTimePeriodVM.wToDateTime = ((DateTime)LoginInfo.wInputDate).AddDays(7).AddSeconds(-1);
                    _spvm.UcList1VM.SelectedValue = LoginInfo.wDept;
                    _spvm.UcList1VM.wIsEnabled = true;
                }
                return _spvm;
            }
        }

        private DataList<GetShiftUserLstResult> __ShiftUserLstResult = new DataList<GetShiftUserLstResult>();
        public DataList<GetShiftUserLstResult> ShiftUserLstResult { get { return __ShiftUserLstResult; } set { Set(() => ShiftUserLstResult, ref __ShiftUserLstResult, value); } }

        private DataList<GetShiftUserLstResult> __orgShiftUserLstResult = new DataList<GetShiftUserLstResult>();
        public DataList<GetShiftUserLstResult> orgShiftUserLstResult { get { return __orgShiftUserLstResult; } set { Set(() => orgShiftUserLstResult, ref __orgShiftUserLstResult, value); } }

        private string __wHeaderTitle;
        public string wHeaderTitle {
            get { return __wHeaderTitle; }
            set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); }
        }

        private List<Option> __OpLocationGrpLst;
        public List<Option> OpLocationGrpLst {
            get {
                return __OpLocationGrpLst;
            }
            set { Set(() => OpLocationGrpLst, ref __OpLocationGrpLst, value); }
        }

        //private UcPagerViewModel _UcPagerVM;

        //public UcPagerViewModel UcPagerVM {
        //    get {
        //        if (_UcPagerVM == null) {
        //            _UcPagerVM = new UcPagerViewModel();
        //            _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
        //        }
        //        return _UcPagerVM;
        //    }
        //}
        //void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "PageNum":
        //        case "PageSize":
        //            LoadData();
        //            break;
        //    }
        //}

        private ICommand _ImportCommand;

        public ICommand ImportCommand {
            get {
                if (_ImportCommand == null) {
                    _ImportCommand = new RelayCommand(OnImportCommand);
                }
                return _ImportCommand;
            }
        }
        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => DelData((GetShiftUserLstResult)param));
                }
                return _delGrid;
            }
        }




        public override void Run_SearchCommand() {
            //Set_Transfer(new Share.Models.TransferModel(), true);
            isImport = false;
            //_UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private void OnImportCommand() {
            ImportData();
        }

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }


        private void LoadData() {
            IsBusy = true;
            try {
                GetShiftUserLstRp _u = _repository.GetShiftUserLst(new GetShiftUserLstRt() {
                    pLineGrp = LoginInfo.wLineGrp
                    ,
                    pDept = _spvm.UcList1VM.SelectedValue
                    ,
                    pCompNo = _spvm.UcCompanyVM.wCompNo
                    ,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn
                    ,
                    pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime
                    ,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pType = "MD"
                    ,
                    //pOperateLocationGrUcPagerVMp = _spvm.UcList2VM.SelectedItem == null ? null : _spvm.UcList2VM.SelectedItem.KeyID,
                    bPageNum = 1,
                    bPageSize = 99999
                });

                if (_u.wRecordCount > 0) {

                    orgShiftUserLstResult = new DataList<GetShiftUserLstResult>();
                    foreach (GetShiftUserLstResult item in _u.wLst) {
                        var clone = (GetShiftUserLstResult)Share.Utils.CloneObject(item);
                        orgShiftUserLstResult.Add(clone);
                    }


                    if (ShiftUserLstResult != null) {
                        ShiftUserLstResult.CollectionChanged -= ShiftUserLstResult_CollectionChanged;
                    }

                    ShiftUserLstResult = new DataList<GetShiftUserLstResult>();
                    ShiftUserLstResult.CollectionChanged += ShiftUserLstResult_CollectionChanged;

                    foreach (GetShiftUserLstResult item in new DataList<GetShiftUserLstResult>(_u.wLst)) {

                        ShiftUserLstResult.Add(item);

                    }


                    //_UcPagerVM.RecordCount = ShiftUserLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (ShiftUserLstResult != null)
                        ShiftUserLstResult.Clear();
                    //_UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void ImportData() {
            bool IsSuccess = true;
            __Guid = GenGuid();

            ShiftUserLstResult = new DataList<GetShiftUserLstResult>();
            orgShiftUserLstResult = new DataList<GetShiftUserLstResult>();

            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.
            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                try {
                    string strConn = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + file + "; Extended Properties=\"Excel 12.0;HDR=YES;IMEX=0\"";
                    OleDbConnection conn = new OleDbConnection(strConn);
                    OleDbCommand oconn = new OleDbCommand("select * from [ShiftUser$]", conn);
                    conn.Open();

                    OleDbDataReader myReader = oconn.ExecuteReader(CommandBehavior.CloseConnection);

                    List<ImportShifUsrModel> ImportLst = new List<ImportShifUsrModel>();
                    int _ExcelRow = 1;
                    while (myReader.Read()) {

                        if (myReader[Lang.wDutyComp].ToString() == string.Empty ||
                            myReader[Lang.global_txtShiftNo].ToString() == string.Empty ||
                            myReader[Lang.global_txtStartDate].ToString() == string.Empty ||
                            myReader[Lang.wEndDate].ToString() == string.Empty ||
                            myReader[Lang.global_txtStartTime].ToString() == string.Empty ||
                            myReader[Lang.wDateTo].ToString() == string.Empty ||
                            myReader[Lang.global_txtUserID].ToString() == string.Empty ||
                            myReader[Lang.txtShowUsrCName].ToString() == string.Empty
                            //myReader[Lang.wDepartment].ToString() == string.Empty
                            ) {
                            ShowMessage(DialogType.Information,
                                Lang.global_msgErrCorrectRow + (_ExcelRow + 1) + ", " + Lang.global_msgErrUploadAgain, 6, true);
                            conn.Close();
                            return;
                        }

                        ImportShifUsrModel data = new ImportShifUsrModel();
                        data.wDutyCageCodeIn = (string)myReader[Lang.wDutyComp].ToString();
                        data.wShift = (string)myReader[Lang.global_txtShiftNo].ToString();
                        data.wStartDate = (string)myReader[Lang.global_txtStartDate].ToString();
                        data.wEndDate = (string)myReader[Lang.wEndDate].ToString();
                        data.wStartTime = (string)myReader[Lang.global_txtStartTime].ToString();
                        data.wEndTime = (string)myReader[Lang.wDateTo].ToString();
                        data.wShiftUsrId = (string)myReader[Lang.global_txtUserID].ToString();
                        data.wUserCName = (string)myReader[Lang.txtShowUsrCName].ToString();
                        //data.wDeptCode = (string)myReader[Lang.wDepartment].ToString();

                        ImportLst.Add(data);
                        _ExcelRow++;
                    }

                    //List<GetShiftUserLstResult> _rst = new List<GetShiftUserLstResult>();
                    int _rowNum = 0;
                    int _curRowNum = 0;
                    ShiftUserLstResult = new DataList<GetShiftUserLstResult>();
                    ShiftUserLstResult.CollectionChanged += ShiftUserLstResult_CollectionChanged;
                    foreach (ImportShifUsrModel _row in ImportLst.GroupBy(g => new {
                        //g.wDeptCode,
                        g.wDutyCageCodeIn, g.wEndDate, g.wEndTime, g.wShift, g.wShiftUsrId, g.wStartDate,
                        g.wStartTime, g.wUserCName
                    }).Select(g => g.First()).ToList()) {


                        if (ValidateRow(_row, _rowNum)) {

                            DateTime _startDate = Convert.ToDateTime(_row.wStartDate).Date;
                            DateTime _endDate = Convert.ToDateTime(_row.wEndDate).Date;
                            TimeSpan _startTime = TimeSpan.Parse(_row.wStartTime);
                            TimeSpan _endTime = TimeSpan.Parse(_row.wEndTime);

                            double _DateDiff = (_endDate - _startDate).TotalDays;

                            for (int i = 0; i <= _DateDiff; i++) {
                                DateTime _wStartDt = _startDate.AddDays(i).AddHours(_startTime.Hours).AddMinutes(_startTime.Minutes);
                                DateTime _wEndDt = _startDate.AddDays(i).AddHours(_endTime.Hours).AddMinutes(_endTime.Minutes);
                                DateTime _wStartDate = _startDate.AddDays(i).AddHours(_startTime.Hours).AddMinutes(_startTime.Minutes);
                                DateTime _wEndDate = _startDate.AddDays(i).AddHours(_endTime.Hours).AddMinutes(_endTime.Minutes);
                                DateTime _wStartTime = _startDate.AddDays(i).AddHours(_startTime.Hours).AddMinutes(_startTime.Minutes);
                                DateTime _wEndTime = _startDate.AddDays(i).AddHours(_endTime.Hours).AddMinutes(_endTime.Minutes);

                                ShiftUserLstResult.Add(new GetShiftUserLstResult {
                                    wRowNum = _curRowNum + 1,
                                    wCompNo = LoginInfo.wCompNo,
                                    //wDeptCode = _row.wDeptCode,
                                    wCageCodeIn = LoginInfo.wCageCodeIn,
                                    wLineGrp = LoginInfo.wLineGrp,
                                    wDutyCageCodeIn = _row.wDutyCageCodeIn,
                                    wDate = _startDate.AddDays(i),
                                    wShift = Convert.ToChar(_row.wShift),
                                    wShiftUsrId = _row.wShiftUsrId,
                                    wUserCName = _row.wUserCName,
                                    wStartDt = _wStartDt,
                                    wEndDt = _wEndDt <= _wStartDt ? _wEndDt.AddDays(1) : _wEndDt,
                                    wStartDate = _wStartDate,
                                    wEndDate = _wEndDate <= _wStartDate ? _wEndDate.AddDays(1) : _wEndDate,
                                    wStartTime = _wStartTime,
                                    wEndTime = _wEndTime <= _wStartTime ? _wEndTime.AddDays(1) : _wEndTime,
                                    wUpdBy = LoginInfo.wUserRid ?? 0,
                                    wUpdDt = DateTime.Now,
                                    wGuid = __Guid,
                                    wType = "MD",
                                    wOperateLocationGrp = null



                                });
                                _curRowNum++;
                                _startDate = _startDate.AddDays(i);
                            }

                            _rowNum++;
                        } else {

                            IsSuccess = false;
                            conn.Close();
                            return;
                        }

                    }

                    isImport = true;

                    conn.Close();


                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
            }
        }

        private void ShiftUserLstResult_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetShiftUserLstResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= ShiftUserLstResult_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetShiftUserLstResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += ShiftUserLstResult_item_PropertyChanged;
                }
            }
        }

        private void ShiftUserLstResult_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            GetShiftUserLstResult _data = (GetShiftUserLstResult)sender;


            if (e.PropertyName == "wStartDate") {

                if (_data.wStartDate.Value.Date != _data.wDate) {

                    ShowMessage(DialogType.Caution, Lang.MsgDiffDate);
                }

                if (_data.wStartDate.Value.AddHours(_data.wStartTime.Value.Hour).AddMinutes(_data.wStartTime.Value.Minute) >= _data.wEndDt) {
                    DateTime _Dt = _data.wStartDate.Value;
                    if (_data.wEndDt.Value.Hour <= _data.wStartDate.Value.Hour && _data.wEndDt.Value.Minute <= _data.wStartDate.Value.Minute) _Dt = _data.wStartDate.Value.AddDays(1).Date;
                    _data.wEndDt = _Dt.AddHours(_data.wEndDt.Value.Hour).AddMinutes(_data.wEndDt.Value.Minute);
                    _data.wEndDate = _Dt.AddHours(_data.wEndDate.Value.Hour).AddMinutes(_data.wEndDate.Value.Minute);
                    _data.wEndTime = _Dt.AddHours(_data.wEndTime.Value.Hour).AddMinutes(_data.wEndTime.Value.Minute);
                    ShowMessage(DialogType.Caution, Lang.MsgStartTimeLaterThenEndTime);
                    ShowMessage(DialogType.Caution, Lang.MsgStartTimeLaterThenEndTime);
                }

                _data.wStartDt = _data.wStartDate.Value.AddHours(_data.wStartTime.Value.Hour).AddMinutes(_data.wStartTime.Value.Minute);

                RaisePropertyChanged("wStartDate");
            }

            if (e.PropertyName == "wStartTime") {
                if (_data.wStartTime >= _data.wEndDt) {
                    DateTime _Dt = _data.wStartDate.Value;
                    if (_data.wEndDt.Value.Hour <= _data.wStartDate.Value.Hour && _data.wEndDt.Value.Minute <= _data.wStartDate.Value.Minute) _Dt = _data.wStartDate.Value.AddDays(1).Date;
                    _data.wEndDt = _Dt.AddHours(_data.wEndDt.Value.Hour).AddMinutes(_data.wEndDt.Value.Minute);
                    _data.wEndDate = _Dt.AddHours(_data.wEndDate.Value.Hour).AddMinutes(_data.wEndDate.Value.Minute);
                    _data.wEndTime = _Dt.AddHours(_data.wEndTime.Value.Hour).AddMinutes(_data.wEndTime.Value.Minute);
                    ShowMessage(DialogType.Caution, Lang.MsgStartTimeLaterThenEndTime);
                    ShowMessage(DialogType.Caution, Lang.MsgStartTimeLaterThenEndTime);
                }

                _data.wStartDt = _data.wStartTime;
                RaisePropertyChanged("wStartTime");
            }

            if (e.PropertyName == "wEndDate") {

                if (_data.wStartDt >= _data.wEndDate.Value.AddHours(_data.wEndTime.Value.Hour).AddMinutes(_data.wEndTime.Value.Minute)) {
                    DateTime _Dt = _data.wStartDt.Value.AddDays(1).Date;
                    _data.wEndDt = _Dt.AddHours(_data.wEndDt.Value.Hour).AddMinutes(_data.wEndDt.Value.Minute);
                    _data.wEndDate = _Dt.AddHours(_data.wEndDate.Value.Hour).AddMinutes(_data.wEndDate.Value.Minute);
                    _data.wEndTime = _Dt.AddHours(_data.wEndTime.Value.Hour).AddMinutes(_data.wEndTime.Value.Minute);
                    ShowMessage(DialogType.Caution, Lang.MsgStartTimeLaterThenEndTime);
                } else {
                    _data.wEndDt = _data.wEndDate.Value.AddHours(_data.wEndTime.Value.Hour).AddMinutes(_data.wEndTime.Value.Minute);
                }
                RaisePropertyChanged("wEndDate");
            }

            if (e.PropertyName == "wEndTime") {
                if (_data.wStartTime >= _data.wEndDt) {
                    DateTime _Dt = _data.wStartDt.Value.AddDays(1).Date;
                    _data.wEndDt = _Dt.AddHours(_data.wEndDt.Value.Hour).AddMinutes(_data.wEndDt.Value.Minute);
                    _data.wEndDate = _Dt.AddHours(_data.wEndDate.Value.Hour).AddMinutes(_data.wEndDate.Value.Minute);
                    _data.wEndTime = _Dt.AddHours(_data.wEndTime.Value.Hour).AddMinutes(_data.wEndTime.Value.Minute);
                    ShowMessage(DialogType.Caution, Lang.MsgStartTimeLaterThenEndTime);
                } else {
                    _data.wEndDate = _data.wEndTime;
                    _data.wEndDt = _data.wEndTime;
                }

                _data.wEndDt = _data.wEndTime;
                RaisePropertyChanged("wEndtime");
            }

        }
        private bool ValidateSave() {
            bool rtn = true;
            List<GetShiftUserLstResult> _UpdateData = new List<GetShiftUserLstResult>(ShiftUserLstResult.GetChange());
            List<GetShiftUserLstResult> text = _UpdateData.Where(x => x.wEndDt > x.wStartDt).ToList();
            if (_UpdateData.Where(x => x.wEndDt < x.wStartDt).Count() > 0) {
                long _rowNum = _UpdateData.Where(x => x.wEndDt < x.wStartDt).Select(x => x.wRowNum).FirstOrDefault() ?? 0;
                rtn = false;

                ShowMessage(DialogType.Caution, Lang.MsgStartTimeLaterThenEndTime_Check + Lang.txtWalk + _rowNum.ToString());
            } else if (_UpdateData.Where(x => x.wStartDt.Value.Date != x.wDate.Date).Count() > 0) {
                long _rowNum = _UpdateData.Where(x => x.wStartDt.Value.Date != x.wDate.Date).Select(x => x.wRowNum).FirstOrDefault() ?? 0;
                rtn = false;
                ShowMessage(DialogType.Caution, Lang.MsgDiffDate_Check + Lang.txtWalk + _rowNum.ToString());
            }

            return rtn;
        }

        private async void SaveData() {


            List<GetShiftUserLstResult> _UpdateData = new List<GetShiftUserLstResult>(GetChangeShiftUserLst());

            if (_UpdateData.Count > 0) {
                if (ValidateSave()) {
                    SetShiftUserLstRt _rt = new SetShiftUserLstRt() {
                        pShiftUserData = _UpdateData.ToArray(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bActionType = isImport ? 'I' : 'U'
                    };
                    SetShiftUserLstRp _rtn = _repository.SetShiftUserLst(_rt);
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        Run_SearchCommand();


                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgFail + "\n" + _rtn.msg);
                    }
                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgInfoNoChange);
            }
        }
        private bool ValidateRow(ImportShifUsrModel pDataRow, int RowNum) {
            string Msg = "";
            bool IsSuccess = true;
            RowNum = RowNum + 2;
            char wShift = ' ';
            DateTime wStartDate;
            DateTime wEndDate;
            TimeSpan wStartTime;
            TimeSpan wEndTime;


            if (!char.TryParse(pDataRow.wShift, out wShift)) {
                Msg = string.Format("{0}{1}, {2} {3}",
                    Lang.global_msgErrFormatInvalid_head, RowNum, Lang.global_txtShiftNo, Lang.global_msgErrFormatInvalid);
                IsSuccess = false;

            } else if (!DateTime.TryParse(pDataRow.wStartDate, out wStartDate)) {
                Msg = string.Format("{0}{1}, {2} {3}",
                    Lang.global_msgErrFormatInvalid_head, RowNum, Lang.global_txtStartDate, Lang.global_msgErrFormatInvalid);
                IsSuccess = false;
            } else if (!DateTime.TryParse(pDataRow.wEndDate, out wEndDate)) {
                Msg = string.Format("{0}{1}, {2} {3}",
                    Lang.global_msgErrFormatInvalid_head, RowNum, Lang.global_txtEndDate, Lang.global_msgErrFormatInvalid);
                IsSuccess = false;
            } else if (!TimeSpan.TryParse(pDataRow.wStartTime, out wStartTime)) {
                Msg = string.Format("{0}{1}, {2} {3}",
                    Lang.global_msgErrFormatInvalid_head, RowNum, Lang.global_txtStartTime, Lang.global_msgErrFormatInvalid);
                IsSuccess = false;
            } else if (!TimeSpan.TryParse(pDataRow.wEndTime, out wEndTime)) {
                Msg = string.Format("{0}{1}, {2} {3}",
                    Lang.global_msgErrFormatInvalid_head, RowNum, Lang.global_txtEndTime, Lang.global_msgErrFormatInvalid);
                IsSuccess = false;
            }
            // else {

            //    DateTime _startDate = Convert.ToDateTime(pDataRow.wStartDate).Date;
            //    DateTime _endDate = Convert.ToDateTime(pDataRow.wEndDate).Date;
            //    TimeSpan _startTime = TimeSpan.Parse(pDataRow.wStartTime);
            //    TimeSpan _endTime = TimeSpan.Parse(pDataRow.wEndTime);

            //    DateTime wStartDt = _startDate.AddHours(_startTime.Hours).AddMinutes(_startTime.Minutes);
            //    DateTime wEndDt = _endDate.AddHours(_endTime.Hours).AddMinutes(_endTime.Minutes);

            //    if (wEndDt < wStartDt) {
            //        Msg = string.Format("{0}{1}, {2}",
            //                            Lang.global_msgErrFormatInvalid_head, RowNum, Lang.MsgStartTimeLaterThenEndTime);
            //        IsSuccess = false;
            //    }

            //}
            //else if (Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(x => x.Key.Equals(pDataRow.wDeptCode)).Count() == 0) {
            //    Msg = string.Format("{0}{1}, {2} {3}",
            //        Lang.global_msgErrFormatInvalid_head, RowNum, Lang.global_txtDept, Lang.global_msgInfoNotFound);
            //    IsSuccess = false;
            //}

            if (!IsSuccess) {
                ShowMessage(DialogType.Information, Msg, 6, true);
            }

            return IsSuccess;
        }
        public string GenGuid() {
            return string.Concat(DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"), "_", LoginInfo.wCompMainNo.ToString().PadRight(4, '0'), "_", "SHU");
        }

        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}&pLineGrp={1}&pCompNo={2}&pDept={3}"
                                                + "&pCageCodeIn={4}&pFDate={5}"
                                                + "&pTDate={6}&pType={7}&pOperateLocationGrp={8}&pPageSize={9}"
                                                , "ExMDShiftUsrTemplate", LoginInfo.wLineGrp, _spvm.UcCompanyVM.wCompNo, _spvm.UcList1VM.SelectedValue, _spvm.UcCompanyVM.wCageCodeIn
                                                , (SearchPanelVM.UcDateTimePeriodVM.wFmTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wFmTime).ToString(ConstantString.STR_DATETIME),
                                                (SearchPanelVM.UcDateTimePeriodVM.wToTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wToTime).ToString(ConstantString.STR_DATETIME), "MD", null, 99999
                                                );

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private void DelData(GetShiftUserLstResult param) {
            //GetShiftUserLstResult item = param as GetShiftUserLstResult;

            if (param.RowID == 0) param.RowID = -1;
            param.RecordState = "D";


            ShiftUserLstResult.Remove(param);


        }


        public DataList<GetShiftUserLstResult> GetChangeShiftUserLst() {
            DataList<GetShiftUserLstResult> _Rtnlst = new DataList<GetShiftUserLstResult>();

            if (ShiftUserLstResult.Count > 0) {
                foreach (GetShiftUserLstResult item in ShiftUserLstResult) {
                    PropertyInfo _prop = item.GetType().GetProperty("RecordState");
                    long _TmpRowID = (long)(item.GetType().GetProperty("RowID").GetValue(item, null) ?? 0);

                    //Insert
                    if (_TmpRowID == 0) {
                        _prop.SetValue(item, "I", null);
                        continue;
                    }

                    //Update
                    if (orgShiftUserLstResult.Where(q => (long)q.GetType().GetProperty("RowID").GetValue(q, null) == _TmpRowID).Any()) {
                        PropertyInfo[] _properties = item.GetType().GetProperties();
                        foreach (PropertyInfo _propCompare in _properties) {
                            if (_propCompare.Name != "RecordState" && _propCompare.Name != "RowID") {
                                object a = item.GetType().GetProperty(_propCompare.Name).GetValue(item, null);
                                object b = orgShiftUserLstResult.Where(q => (long)q.GetType().GetProperty("RowID").GetValue(q, null) == _TmpRowID)
                                    .Select(s => s.GetType().GetProperty(_propCompare.Name).GetValue(s, null)).FirstOrDefault();
                                if (!object.Equals(a, b)) {
                                    _prop.SetValue(item, "U", null);
                                    continue;
                                }
                            }
                        }
                    }
                }

                _Rtnlst = new DataList<GetShiftUserLstResult>(ShiftUserLstResult.Where(q => (q.GetType().GetProperty("RecordState").GetValue(q) ?? "").ToString() != "N"));
            }

            //Delete
            foreach (GetShiftUserLstResult item in orgShiftUserLstResult) {
                List<long> _idList = ShiftUserLstResult.Select(s => (long)s.GetType().GetProperty("RowID").GetValue(s, null)).ToList();
                long _TmpRowID = (long)(item.GetType().GetProperty("RowID").GetValue(item, null) ?? 0);

                if (!_idList.Contains(_TmpRowID) && _TmpRowID != 0) {
                    item.GetType().GetProperty("RecordState").SetValue(item, "D");
                    _Rtnlst.Add(item);

                    continue;
                }
            }

            return _Rtnlst;
        }


    }



}


