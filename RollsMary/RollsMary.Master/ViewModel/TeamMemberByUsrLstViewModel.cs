using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 員工組別管理
    /// </summary>
    public class TeamMemberByUsrLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (__spvm != null) {
                __spvm.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamMemberByUsrLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties


        public TeamMemberByUsrLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TEAMMEMBERBYUSRLST;
            ModuleTitle = "TEAMMEMBERBYUSRLST";
            TitleName = Lang.typeTEAMMEMBERBYUSRLST_Core;
            base.Set_ViewModel();

        }


        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new GetTeamMemberLst_ByUsrResult(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TEAMMEMBERDTL };
            CreatePage(typeof(TeamMemberByUsrDtlView).Module.Name, typeof(TeamMemberByUsrDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetTeamMemberLst_ByUsrResult member = pRecord as GetTeamMemberLst_ByUsrResult;
            ModelBase _param = new ModelBase() { bData = member, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TEAMMEMBERBYUSRDTL, bRowID = member.wUsrRid };

            CreatePage(typeof(TeamMemberByUsrDtlView).Module.Name, typeof(TeamMemberByUsrDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadTeamMembersData();
                    break;
            }
        }
        #endregion


        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                try {
                    return _selectionChangedCommand ?? new RelayCommand<GetTeamMemberLst_ByUsrResult>((param) => OnSelectionChangedCommand(param));
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
                return null;
            }
        }

        //public long TeamID { get; set; }
        private GetTeamMemberLst_ByUsrResult _TeamMember;
        public GetTeamMemberLst_ByUsrResult TeamMember {
            get { return _TeamMember; }
            set {
                Set(() => TeamMember, ref _TeamMember, value);
                RaisePropertyChanged("VisReturnPanel");
            }
        }

        private void OnSelectionChangedCommand(GetTeamMemberLst_ByUsrResult selection) {
            try {
                TeamMember = selection;
                if (TeamMember != null)
                    LoadTeamData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        #region VisReturnPanel
        private Visibility _visReturnPanel;
        public Visibility VisReturnPanel {
            get {
                _visReturnPanel = (TeamMember != null) ? Visibility.Visible : Visibility.Collapsed;
                return _visReturnPanel;
            }

        }
        #endregion

        #region Data Binding


        private ObservableCollection<GetTeamLst_ByUsrResult> __CRMTeamData;
        public ObservableCollection<GetTeamLst_ByUsrResult> CRMTeamData {
            get { return __CRMTeamData; }
            set { Set(() => CRMTeamData, ref __CRMTeamData, value); }
        }


        private ObservableCollection<GetTeamMemberLst_ByUsrResult> __CRMTeamMembersData;
        public ObservableCollection<GetTeamMemberLst_ByUsrResult> CRMTeamMembersData {
            get { return __CRMTeamMembersData; }
            set { Set(() => CRMTeamMembersData, ref __CRMTeamMembersData, value); }
        }


        #endregion





        #region Function
        private async void LoadTeamData() {

            IsBusy2 = true;
            try {

                GetTeamLst_ByUsrRp _u = await _repository.GetTeamLst_ByUsrAsync(new GetTeamLst_ByUsrRt {
                    pUsrRID = TeamMember.wUsrRid,
                    pDeptRID = 0, //TeamMember.wDeptRid,
                    pInTeam = 'Y'
                });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    CRMTeamData = new ObservableCollection<GetTeamLst_ByUsrResult>(_u.wLst);
                } else {
                    CRMTeamData = new ObservableCollection<GetTeamLst_ByUsrResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy2 = false;
            }

        }

        private async void LoadTeamMembersData() {


            IsBusy = true;
            try {


                GetTeamMemberLst_ByUsrRp _u = await _repository.GetTeamMemberLst_ByUsrAsync(new GetTeamMemberLst_ByUsrRt {
                    pUsrRID = __spvm.UcStaffVM.wRowId,
                    pDeptRID = __spvm.UcDepartmentVM.wDepartmentRid,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {

                    CRMTeamMembersData = new ObservableCollection<GetTeamMemberLst_ByUsrResult>(_u.wLst);
                    _UcPagerVM.RecordCount = CRMTeamMembersData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                } else {
                    CRMTeamMembersData = new ObservableCollection<GetTeamMemberLst_ByUsrResult>(_u.wLst);
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        #endregion

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UsrId,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel
                        });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcDepartment,
                            pUcList_ItemListName = Lang.txtCRMDept,
                            pVisibility = true,
                            pSeq = 2,
                            pParentPanel = ParentPanel.NormalPanel
                        });
                }

                __spvm.UcDepartmentVM.IsShowTeam = false;
                __spvm.UcDepartmentVM.IsShowTeamMember = false;

                return __spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        #endregion
    }


}
