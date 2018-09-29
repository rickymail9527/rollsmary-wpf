using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.Agent.Service;
using RollsMary.Agent.AgentService;
using RollsMary.Share.Global.Constants;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using System;
using Microsoft.Win32;
using System.IO;
using System.Windows.Data;
using GemBox.Spreadsheet;
using RollsMary.Share;
using RollsMary.Share.Models;

namespace RollsMary.Agent.ViewModel {
    public class ImportRoveViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        #region private properties
        private AgentRepository _repository = new AgentRepository();
        List<GetAgentRoveListResult> __agentLst = new List<GetAgentRoveListResult>();
        private string __updByActionCode = string.Empty;
        private bool __passCheck = true;
        #endregion private properties

        public ImportRoveViewModel() {

        }
        #region getters and setters
        private bool _IsImportEnable;
        public bool IsImportEnable { get { return _IsImportEnable; } set { Set(() => IsImportEnable, ref _IsImportEnable, value); } }

        private bool _IsSelectEnable;
        public bool IsSelectEnable { get { return _IsSelectEnable; } set { Set(() => IsSelectEnable, ref _IsSelectEnable, value); } }

        private CollectionView _DataRecord;
        public CollectionView DataRecord { get { return _DataRecord; } set { Set(() => DataRecord, ref _DataRecord, value); } }

        private DateTime _InputDate;
        public DateTime InputDate { get { return _InputDate; } set { Set(() => InputDate, ref _InputDate, value); } }

        private ObservableCollection<GetRoveTran_ByRowIDResult> _RoveTranLst;
        public ObservableCollection<GetRoveTran_ByRowIDResult> RoveTranLst { get { return _RoveTranLst; } set { Set(() => RoveTranLst, ref _RoveTranLst, value); } }

        private string _DataCount;
        public string DataCount { get { return _DataCount; } set { Set(() => DataCount, ref _DataCount, value); } }

        //user control
        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowLocation = _UcCompanyVM.IsShowCage = _UcCompanyVM.IsShowCurrCode = false;
                }
                return _UcCompanyVM;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        #endregion

        #region ICommand
        private ICommand _SelectExcel;
        public ICommand SelectExcel {
            get {
                if (_SelectExcel == null) {
                    _SelectExcel = new RelayCommand(() => ReadExcel());
                }
                return _SelectExcel;
            }
        }

        private ICommand _AddRoveRecord;
        public ICommand AddRoveRecord {
            get {
                if (_AddRoveRecord == null) {
                    _AddRoveRecord = new RelayCommand(() => AddRoveExp());
                }
                return _AddRoveRecord;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.IMPORTROVE;
            ModuleTitle = Lang.txtImportRove;
            TitleName = Lang.txtImportRove;
            base.Set_ViewModel();
        }
        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //insert the data
            SaveData();
            //reset the button
            IsSelectEnable = true;
            IsImportEnable = false;
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRoveTran_ByRowIDResult>(pListView);
        //}

        #endregion public functions

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;
                IsImportEnable = false;
                IsSelectEnable = true;
                InputDate = DateTime.Now;
                DataRecord = null;

                //add AgentRoveList
                GetAgentRoveListRt _pRt = new GetAgentRoveListRt();
                GetAgentRoveListRp __agent = await _repository.GetAgentRoveLst(_pRt);
                if (__agent != null && __agent.wLst != null) {
                    __agentLst = __agent.wLst.ToList<GetAgentRoveListResult>();
                }
            }
            finally {
                IsBusy = false;
            }
        }
        private async void SaveData() {
            try {
                if (RoveTranLst.Count > 0) {
                    SetBaseRp _rtn = await _repository.SetRoveTran(RoveTranLst.ToList<GetRoveTran_ByRowIDResult>(), 'I');
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    }
                }
            }
            catch (Exception ex) {
                throw ex;
            }
        }
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadRoveData();
                    break;
            }
        }
        private void ReadExcel() {
            OpenFileDialog flDialog = new OpenFileDialog();
            flDialog.Filter = "Excel Files(*.xlsx)|*.xlsx";
            DataRecord = null;
            IsSelectEnable = false;
            try {
                bool res = (bool)flDialog.ShowDialog();
                if (res) {
                    string fileName = flDialog.FileName;

                    if (File.Exists(fileName)) {

                        #region Reading Data From Excel File

                        SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");
                        SpreadsheetInfo.FreeLimitReached += (f, g) => g.FreeLimitReachedAction = FreeLimitReachedAction.ContinueAsTrial;
                        ExcelFile ef = ExcelFile.Load(fileName);
                        ExcelWorksheet objActiveWorkSheet = ef.Worksheets.ActiveWorksheet;

                        int rowIndex = 2;
                        //Iterate through Cells
                        RoveTranLst = new ObservableCollection<GetRoveTran_ByRowIDResult>();
                        string __staffNo = string.Empty;
                        string __agentCode = string.Empty;
                        string __vipNo = string.Empty;
                        string __custName = string.Empty;
                        string __type = string.Empty;
                        decimal __amount = 0;
                        string __remark = string.Empty;
                        string __capitalRemark = string.Empty;
                        DateTime? __startDateTime = new DateTime(1900, 1, 1);
                        DateTime? __endDateTime = new DateTime(1900, 1, 1);
                        decimal? __winLoss = null;
                        decimal? __IOUreturn = null;
                        decimal? __cashChip = null;
                        decimal? __cashOut = null;
                        decimal? __cashChipOut = null;
                        decimal number = 0;

                        //Iterate through Cells
                        for (rowIndex = 2; rowIndex <= objActiveWorkSheet.Rows.Count; rowIndex++) {
                            if (objActiveWorkSheet.Cells[rowIndex - 1, 1].Value != null) {

                                __staffNo = __agentCode = __vipNo = __custName = __type = __remark = __capitalRemark = string.Empty;
                                __amount = 0;
                                __winLoss = __IOUreturn = __cashChip = __cashOut = __cashChipOut = null;
                                __startDateTime = __endDateTime = null;

                                if (objActiveWorkSheet.Cells[rowIndex - 1, 0].Value is string) __staffNo = objActiveWorkSheet.Cells[rowIndex - 1, 0].Value.ToString();
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 1].Value is string) __agentCode = objActiveWorkSheet.Cells[rowIndex - 1, 1].Value.ToString();
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 2].Value is string) __vipNo = objActiveWorkSheet.Cells[rowIndex - 1, 2].Value.ToString();
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 3].Value is string) __custName = objActiveWorkSheet.Cells[rowIndex - 1, 3].Value.ToString();
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 4].Value is string) __type = objActiveWorkSheet.Cells[rowIndex - 1, 4].Value.ToString();
                                if (Decimal.TryParse(objActiveWorkSheet.Cells[rowIndex - 1, 5].Value.ToString(), out number)) {
                                    Decimal.TryParse(objActiveWorkSheet.Cells[rowIndex - 1, 5].Value.ToString(), out __amount);
                                    __amount = __amount * 10000;
                                }
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 6].Value is string) __remark = objActiveWorkSheet.Cells[rowIndex - 1, 6].Value.ToString();
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 7].Value is string) __capitalRemark = objActiveWorkSheet.Cells[rowIndex - 1 - 1, 7].Value.ToString();
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 8].Value is string) __startDateTime = Utils.StringToDateTime(objActiveWorkSheet.Cells[rowIndex - 1, 8].Value.ToString());
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 9].Value is string) __endDateTime = Utils.StringToDateTime(objActiveWorkSheet.Cells[rowIndex - 1, 9].Value.ToString());
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 13].Value is string && Decimal.TryParse(objActiveWorkSheet.Cells[rowIndex - 1, 10].Value.ToString(), out number)) {
                                    __winLoss = Convert.ToDecimal(objActiveWorkSheet.Cells[rowIndex - 1, 10].Value);
                                    __winLoss = __winLoss * 10000;
                                }
                                if (objActiveWorkSheet.Cells[rowIndex, 13].Value is string && Decimal.TryParse(objActiveWorkSheet.Cells[rowIndex - 1 - 1, 11].Value.ToString(), out number)) {
                                    __IOUreturn = Convert.ToDecimal(objActiveWorkSheet.Cells[rowIndex - 1, 11].Value);
                                    __IOUreturn = __IOUreturn * 10000;
                                }
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 13].Value is string && Decimal.TryParse(objActiveWorkSheet.Cells[rowIndex - 1, 12].Value.ToString(), out number)) {
                                    __cashChip = Convert.ToDecimal(objActiveWorkSheet.Cells[rowIndex - 1, 12].Value);
                                    __cashChip = __cashChip * 10000;
                                }
                                if (objActiveWorkSheet.Cells[rowIndex - 1, 13].Value is string && Decimal.TryParse(objActiveWorkSheet.Cells[rowIndex - 1, 13].Value.ToString(), out number)) {
                                    __cashOut = Convert.ToDecimal(objActiveWorkSheet.Cells[rowIndex - 1, 13].Value);
                                    __cashOut = __cashOut * 10000;
                                }
                                if (objActiveWorkSheet.Cells[rowIndex, 14].Value is string && Decimal.TryParse(objActiveWorkSheet.Cells[rowIndex - 1, 14].Value.ToString(), out number)) {
                                    __cashChipOut = Convert.ToDecimal(objActiveWorkSheet.Cells[rowIndex - 1, 14].Value);
                                    __cashChipOut = __cashChipOut * 10000;
                                }
                                RoveTranLst.Add(
                                    new GetRoveTran_ByRowIDResult() {
                                        wStaffNo = __staffNo,
                                        wAgentCode = __agentCode,
                                        wVIPNo = __vipNo,
                                        wCustName = __custName,
                                        wStatus = 'A',
                                        wType = __type,
                                        wAmount = __amount,
                                        wRemark = __remark,
                                        wCapital = __capitalRemark,
                                        wStartDateTime = __startDateTime,
                                        wEndDateTime = __endDateTime,
                                        wWinLoss = __winLoss,
                                        wIOUReturn = __IOUreturn,
                                        wCashChip = __cashChip,
                                        wCashOut = __cashOut,
                                        wCashChipOut = __cashChipOut,
                                        wCompName = UcCompanyVM.SelectedCompany.wCName ?? LoginInfo.wCompCName,
                                        wCompNo = UcCompanyVM.SelectedCompany.wCompNo != null ? LoginInfo.wCompNo : 0,
                                        wCurDateTime = InputDate
                                    });

                            }

                        }

                        #endregion
                        bool flag = checkData(RoveTranLst);
                        if (flag) {
                            if (rowIndex - 2 > 0) {
                                DataCount = (rowIndex - 3).ToString();
                                UcPagerVM.PageSize = 10;
                                UcPagerVM.RecordCount = rowIndex - 3;
                                DataRecord = new CollectionView(LinqPage(UcPagerVM.PageSize, UcPagerVM.PageNum));
                                IsImportEnable = true;
                            }
                            else {
                                IsSelectEnable = true;
                                ShowMessage(DialogType.Information, Lang.global_msgErrRecordNotFound);
                            }
                        }
                        else {
                            RoveTranLst.Clear();
                            IsSelectEnable = true;
                            DataCount = "0";
                        }
                    }
                }
                else { // file not exists
                    IsSelectEnable = true;
                    ShowMessage(DialogType.Information, Lang.global_msgErrRecordNotFound);
                }
            }
            catch (Exception) {
                IsSelectEnable = true;
                ShowMessage(DialogType.Information, Lang.global_MsgXlsxError);
            }
        }
        private void AddRoveExp() {
            __passCheck = checkData(RoveTranLst);
            if (__passCheck) {
                IsImportEnable = IsSelectEnable = false;
                Check_ActionCodeProcess("IMPORT", new ModelBase() { });
            }
        }
        private bool checkData(ObservableCollection<GetRoveTran_ByRowIDResult> _lst) {
            bool _p = true;
            GetAgentRoveListResult _agent = new GetAgentRoveListResult();
            GetRoveTran_ByRowIDResult _currRove = new GetRoveTran_ByRowIDResult();
            if (RoveTranLst.Count > 0) {
                // found agent data and Check data correctness
                foreach (GetRoveTran_ByRowIDResult _rove in _lst) {
                    _currRove = _rove;
                    _agent = __agentLst.Where(q => q.wAgentCode == _rove.wAgentCode).FirstOrDefault();
                    if (_agent != null) {
                        _rove.wAgentCodeIn = _agent.wAgentCodeIn;
                    }
                    else {
                        _p = false;
                        break;
                    }
                    if (String.IsNullOrEmpty(_rove.wCustName)) {
                        _rove.wCustName = _agent.wCLastName + _agent.wCFirstName;
                    }
                    if (String.IsNullOrEmpty(_rove.wType) || _rove.wAmount == 0) {
                        _p = false;
                        break;
                    }
                }
            }

            if (!_p) {
                string msg = String.Format(Lang.txtAgentFormat, Lang.global_msgErrRecordNotFound, _currRove.wAgentCode);
                ShowMessage(DialogType.Information, msg);
            }

            return _p;
        }
        private void LoadRoveData() {
            if (DataRecord == null) {
                return;
            }
            DataRecord = new CollectionView(LinqPage(UcPagerVM.PageSize, UcPagerVM.PageNum));
        }
        private List<GetRoveTran_ByRowIDResult> LinqPage(int PageSize, int PageIndex) {
            return RoveTranLst.Skip((UcPagerVM.PageNum - 1) * (UcPagerVM.PageSize)).Take(UcPagerVM.PageSize).ToList<GetRoveTran_ByRowIDResult>();
        }
        #endregion private functions

    }
}
