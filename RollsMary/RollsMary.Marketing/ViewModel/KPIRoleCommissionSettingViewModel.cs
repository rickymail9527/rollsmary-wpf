using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Forms;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class KPIRoleCommissionSettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<KPIRoleCommissionSettingViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public KPIRoleCommissionSettingViewModel(IMarketingRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.KPIROLECOMMSET;
            ModuleTitle = Lang.typeKPIROLECOMMSET_Core;
            TitleName = Lang.typeKPIROLECOMMSET_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, false);
            //Run_Base_Command(CommandLst.SearchCommand);
            // _UcPagerVM.PageNum = 1;
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();


            //Load_Data();




        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBPlaySetResult>(pListView);
        //}

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 1,
                        pVisibility = true,
                        pDateIsShowDate = false,
                        pDateIsShowYear = false,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wYearMth,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.MDTeamLst.OptionsAll, pUcList_ItemListName = Lang.txtGroupID, pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TeamRoleLst.OptionsAll_KPI, pUcList_ItemListName = Lang.wRole, pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single });


                    if (TeamLst_All.Count == 0) {
                        TeamLst_All.Add(new Option {
                            KeyID = 0,
                            Title = Lang.txtAll
                        });

                        foreach (var item in UcTeamVM.AllTeamResult.Where(x => x.wDeptCode == "DEVELOP").Select(i => new { i.RowID, i.wName }).Distinct()) {
                            TeamLst_All.Add(new Option {
                                KeyID = item.RowID,
                                Title = item.wName
                            });
                        }
                    }
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = TeamLst_All, pUcList_ItemListName = Lang.txtTeam, pUcList_ShowType = UcListShowType.ComboBox

                    });



                }
                return _spvm;
            }
        }

        #endregion

        #region Command

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            Load_Data(true);
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            Insert_Data();
            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            if (DataSet.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetKPIRoleCommSetResult)param));
                }
                return __DelCommand;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;

                }
                return _UcPagerVM;
            }
        }

        private ICommand _ImportCommand;

        public ICommand ImportCommand {
            get {
                if (_ImportCommand == null) {
                    _ImportCommand = new RelayCommand(OnImportCommand);
                }
                return _ImportCommand;
            }
        }

        private ICommand _ExportSampleCommand;

        public ICommand ExportSampleCommand {
            get {
                if (_ExportSampleCommand == null) {
                    _ExportSampleCommand = new RelayCommand(OnExcelReport);
                }
                return _ExportSampleCommand;
            }
        }
        #endregion

        #region Data Binding

        private DataList<GetKPIRoleCommSetResult> __DataSet = null;

        public DataList<GetKPIRoleCommSetResult> DataSet {
            get { return __DataSet; }
            set {
                Set(() => DataSet, ref __DataSet, value);
                //_UcPagerVM.PageNum = 1;
            }
        }

        private UcDepartmentViewModel _UcTeamVM;
        public UcDepartmentViewModel UcTeamVM {
            get {
                //Load when using control
                if (_UcTeamVM == null) {
                    _UcTeamVM = new UcDepartmentViewModel();

                }
                return _UcTeamVM;
            }
        }

        private List<Option> _TeamLst = new List<Option>();
        public List<Option> TeamLst {
            get {
                return _TeamLst;
            }
            set { Set(() => TeamLst, ref _TeamLst, value); }
        }

        private List<Option> _TeamLst_All = new List<Option>();
        public List<Option> TeamLst_All {
            get {
                return _TeamLst_All;
            }
            set { Set(() => TeamLst_All, ref _TeamLst_All, value); }
        }


        //#region Function

        //_UcUnderPagerVM_PropertyChanged
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        //Run_Base_Command(CommandLst.SearchCommand);
                        Load_Data();
                    } else {
                        //Load_Data();
                    }
                    break;
            }
        }

        private async void Load_Data(bool search = false) {
            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;

                IsBusy = true;

                if (TeamLst.Count == 0)
                    foreach (var item in UcTeamVM.AllTeamResult.Where(x => x.wDeptCode == "DEVELOP").Select(i => new { i.RowID, i.wName }).Distinct()) {
                        TeamLst.Add(new Option {
                            KeyID = item.RowID,
                            Title = item.wName
                        });
                    }

                GetKPIRoleCommSetRt _rt = new GetKPIRoleCommSetRt();
                if (search) {
                    _rt.pRowID = 0;
                    _rt.pYearMth = _spvm.UcDateVM.wYearMth;
                    _rt.pGroupID = _spvm.UcList1VM.SelectedItem.Key;
                    _rt.pRole = _spvm.UcList2VM.SelectedItem.Key;
                    _rt.pTeamRid = _spvm.UcList3VM.SelectedItem.KeyID ?? 0;
                } else {
                    _rt.pRowID = 0;
                    _rt.pYearMth = null;
                    _rt.pRole = null;
                    _rt.pGroupID = null;
                    _rt.pTeamRid = 0;
                }


                GetKPIRoleCommSetRp _u = await _repository.GetKPIRoleCommSetAsync(_rt);

                if (_u.wRecordCount > 0) {
                    DataSet = new DataList<GetKPIRoleCommSetResult>(_u.wLst.Skip(pageNum * pageSize).Take(pageSize));

                    _UcPagerVM.RecordCount = _u.wLst.Count();

                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();


                } else {
                    DataSet = new DataList<GetKPIRoleCommSetResult>();
                    _UcPagerVM.RecordCount = 0;
                }

                Set_CommandEnable(CommandLst.AddCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {
            DataSet.Insert(0, new GetKPIRoleCommSetResult() {
                DeleteVisibility = Visibility.Visible,
                wYearMth = _spvm.UcDateVM.wYearMth,
                YearMth_Year = _spvm.UcDateVM.wYear,
                YearMth_Month = _spvm.UcDateVM.wMonth,
                wCommRate = 0,
                wStatus = "A",
                wUpdBy = 0,
                wUpdDt = DateTime.Now,
                wEnableEdit = true,
                wTeamRid = TeamLst.Select(x => x.KeyID).FirstOrDefault() ?? 0,
                RecordState = "I"
            });
        }

        private void Del_Data(GetKPIRoleCommSetResult pItem) {
            DataSet.Remove(pItem);
        }

        private void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetKPIRoleCommSetResult> UpdateData = DataSet.GetChange();
                List<GetReturnMCommSetResult> _rtData = new List<GetReturnMCommSetResult>();

                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                    item.wYearMth = item.YearMth_Year + item.YearMth_Month;

                    GetReturnMCommSetResult data = new GetReturnMCommSetResult() {
                        RowID = item.RowID,
                        wYearMth = item.wYearMth,
                        wRole = item.wRole,
                        wCommRate = item.wCommRate,
                        wStatus = item.wStatus,
                        wUpdBy = item.wUpdBy,
                        wUpdDt = item.wUpdDt,
                        wGroupID = item.wGroupID,
                        wKPIType = "RollComm_MD",
                        wTeamRid = item.wTeamRid,
                        RecordState = item.RecordState

                    };
                    _rtData.Add(data);
                }

                UpdateData.OrderBy(a => a.RecordState); //allow delete record run first

                SetEReturnMCommSetRt _rt = new SetEReturnMCommSetRt() {
                    pData = _rtData.ToArray(),
                    bMainCompNo = LoginInfo.wCompNo
                };


                SetEReturnMCommSetRp _u = _repository.SetEReturnMCommSet(_rt);

                if (_u.msg == "OK") {
                    Load_Data(true);
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void OnImportCommand() {
            Check_ActionCodeProcess("UPDATE", new ModelBase() {
                bActionType = ActionType.UPDATE
            }, ViewModelCode.KPIROLECOMMSET);
        }

        private async void ImportData() {
            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.

            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                IsBusy = true;
                try {
                    List<KPIRoleCommSetImportModel> _import = await Task.Run(() => Utils.ImportFromExcelWithModelDesc<KPIRoleCommSetImportModel>(file));
                    List<GetReturnMCommSetResult> _rtData = new List<GetReturnMCommSetResult>();

                    foreach (var item in _import) {

                        GetReturnMCommSetResult data = new GetReturnMCommSetResult() {
                            RowID = 0,
                            wYearMth = item.wYear + item.wMonth.PadLeft(2, '0'),
                            wRole = item.wRole,
                            wCommRate = item.wCommRate,
                            wStatus = "A",
                            wUpdBy = UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wGroupID = item.wGroupID,
                            wKPIType = "RollComm_MD",
                            wTeamRid = TeamLst.Where(m => m.Title == item.wTeamName).Select(s => s.KeyID).FirstOrDefault() ?? 0,
                            RecordState = "I"

                        };
                        _rtData.Add(data);
                    }

                    if (!ImportValidation(_rtData)) {
                        return;
                    }

                    _rtData.OrderBy(a => a.RecordState); //allow delete record run first

                    SetEReturnMCommSetRt _rt = new SetEReturnMCommSetRt() {
                        pData = _rtData.ToArray(),
                        bMainCompNo = LoginInfo.wCompNo
                    };

                    SetEReturnMCommSetRp _u = await Task.Run(() => _repository.SetEReturnMCommSet(_rt));

                    if (_u.msg == "OK") {
                        Load_Data(true);
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private bool ImportValidation(List<GetReturnMCommSetResult> toValid) {
            Dictionary<string, bool> lst = new Dictionary<string, bool>();
            lst.Add(string.Format("{0} {1}", Lang.global_txtTeam, Lang.global_txtIsRequired), toValid.Any(m => m.wTeamRid == 0));
            lst.Add(string.Format("{0} {1}", Lang.txtGroupID, Lang.global_txtIsRequired), toValid.Any(m => string.IsNullOrEmpty(m.wGroupID)));
            lst.Add(string.Format("{0} {1}", Lang.wRole, Lang.global_txtIsRequired), toValid.Any(m => string.IsNullOrEmpty(m.wRole)));

            return DoValidation(lst);
        }

        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}"
                                                , "ExKPIRoleCommSet_Template"
                                                );

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null) {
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "UPDATE":
                    ImportData();
                    break;
            }

        }

        #endregion

    }
}
