using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.Master.ViewModel {
    public class TeamTargetSettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamTargetSettingViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository __repository;
        #endregion

        #region Constructor
        public TeamTargetSettingViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region getters and setters
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcDepartment, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private DataList<GetTeamTargetSetResult> __TeamTargetSetData = null;
        public DataList<GetTeamTargetSetResult> TeamTargetSetData { get { return __TeamTargetSetData; } set { Set(() => TeamTargetSetData, ref __TeamTargetSetData, value); } }

        private string __HideColumns = "30";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion

        #region Command

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetTeamTargetSetResult)param));
                }
                return __DelCommand;
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TEAMTARGET_SETTING;
            ModuleTitle = Lang.typeTEAMTARGET_SETTING_Core;
            TitleName = Lang.typeTEAMTARGET_SETTING_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            //Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();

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

            if (TeamTargetSetData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            Save_Data();

            base.Run_SaveCommand();
        }

        private ICommand __CopyLastMthCommand;
        public ICommand CopyLastMthCommand {
            get {
                if (__CopyLastMthCommand == null) {
                    __CopyLastMthCommand = new RelayCommand(() => OnCopyLastMthCommand());
                }
                return __CopyLastMthCommand;
            }
        }

        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;

                GetTeamTargetSetRp _u = await __repository.GetTeamTargetSetAsync(new GetTeamTargetSetRt() {
                    pTeamName = "",
                    pDeptRid = _spvm.UcDepartmentVM.wDepartmentRid,
                    pDeptCode = "",
                    pLineGrp = "",
                    pTeamRid = _spvm.UcDepartmentVM.wTeamRid,
                    pYearMth = _spvm.UcDateVM.wYearMth
                });

                if (_u.wRecordCount > 0) {
                    TeamTargetSetData = new DataList<GetTeamTargetSetResult>(_u.wLst.OrderBy(o => o.RowID).ThenBy(o => o.wTeamRid).ThenBy(o => o.wTeamName));
                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                } else {
                    TeamTargetSetData = new DataList<GetTeamTargetSetResult>();
                }

                Set_CommandEnable(CommandLst.AddCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {
            if (_spvm.UcDepartmentVM.wTeamRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtTeam));
            } else {
                TeamTargetSetData.Add(new GetTeamTargetSetResult() {
                    RowID = 0,
                    wDeptRid = _spvm.UcDepartmentVM.wDepartmentRid,
                    wDeptName = _spvm.UcDepartmentVM.SelectedDeptName,
                    wTeamRid = _spvm.UcDepartmentVM.wTeamRid,
                    wTeamName = _spvm.UcDepartmentVM.SelectedTeamName,
                    wType = "",
                    wYearMth = _spvm.UcDateVM.wYearMth,
                    wTarget = 0,
                    wStatus = 'A'
                });
            }
        }

        private void SetInitSearchPanel() {
            // 部門, 小組, 組員
            _spvm.UcDepartmentVM.wDepartmentRid = 0;
            _spvm.UcDepartmentVM.IsShowTeamMember = false;
            _spvm.UcDepartmentVM.IsShowDepartment = true;
            _spvm.UcDepartmentVM.IsShowTeam = true;
        }

        private void Del_Data(GetTeamTargetSetResult pItem) {
            TeamTargetSetData.Remove(pItem);
        }

        private void Save_Data() {
            IsBusy = true;
            try {
                DataList<GetTeamTargetSetResult> UpdateData = TeamTargetSetData.GetChange();
                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                }
                SetTeamTargetSetRp _u = __repository.SetTeamTargetSet(new SetTeamTargetSetRt() { bMainCompNo = LoginInfo.wCompMainNo, pLst = UpdateData.ToArray() });

                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            } finally {
                IsBusy = false;
            }
        }

        private async void OnCopyLastMthCommand() {

            if (_spvm.UcDepartmentVM.wTeamRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtTeam));
                return;
            }

            string _year = _spvm.UcDateVM.wYearMth.ToString().Substring(0, 4);
            string _Month = _spvm.UcDateVM.wYearMth.ToString().Substring(4, 2);

            string _LastYearMth = new DateTime(Int16.Parse(_year), Int16.Parse(_Month), 1).AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);

            try {
                IsBusy = true;


                GetTeamTargetSetRp _u = await __repository.GetTeamTargetSetAsync(new GetTeamTargetSetRt() {
                    pTeamName = "",
                    pDeptRid = _spvm.UcDepartmentVM.wDepartmentRid,
                    pDeptCode = "",
                    pLineGrp = "",
                    pTeamRid = _spvm.UcDepartmentVM.wTeamRid,
                    pYearMth = _LastYearMth
                });

                if (_u.wRecordCount > 0) {

                    _u.wLst.Where(x => (x.wDeptRid == _spvm.UcDepartmentVM.wDepartmentRid || _spvm.UcDepartmentVM.wDepartmentRid == 0)
                        && (x.wTeamRid == _spvm.UcDepartmentVM.wTeamRid || _spvm.UcDepartmentVM.wTeamRid == 0)
                    ).ToList().ForEach(x => {
                        x.RowID = 0;
                        x.wUpdBy = LoginInfo.wUserRid ?? 0;
                        x.wUpdByCName = LoginInfo.wCName;
                        x.wUpdDt = DateTime.Now;
                        x.wYearMth = _spvm.UcDateVM.wYearMth;
                        x.RecordState = "I";


                    });

                    TeamTargetSetData = new DataList<GetTeamTargetSetResult>(_u.wLst.OrderBy(o => o.RowID).ThenBy(o => o.wTeamRid).ThenBy(o => o.wTeamName));

                    Set_CommandEnable(CommandLst.AddCommand, true, false);
                    Set_CommandEnable(CommandLst.SaveCommand, true, false);

                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                } else {
                    TeamTargetSetData = new DataList<GetTeamTargetSetResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }



            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}
