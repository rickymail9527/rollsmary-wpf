using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 部門組別管理
    /// </summary>
    public class TeamMemberLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamMemberLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties


        public TeamMemberLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TEAMMEMBERLST;
            ModuleTitle = "TEAMMEMBERLST";
            TitleName = Lang.typeTEAMMEMBERLST_Core;
            base.Set_ViewModel();

        }


        public override void Preload() {

            Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.SearchCommand, true);
            Set_CommandEnable(CommandLst.ResetCommand, true);

            __spvm.UcList2VM.SelectedValue = "A";

            LoadTeamData();

            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadTeamData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadTeamData();
            //__spvm.UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new GetTeamMemberListResult(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.TEAMMEMBERDTL };
            CreatePage(typeof(TeamMemberDtlView).Module.Name, typeof(TeamMemberDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);

            //CreatePopup(typeof(TeamMemberDtlView), "TeamMemberDtl", _param, true, _param.bActionType);

            LoadTeamData();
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
            GetTeamListResult team = pRecord as GetTeamListResult;
            ModelBase _param = new ModelBase() { bData = team, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TEAMMEMBERDTL, bRowID = team.RowID.GetValueOrDefault() };

            CreatePage(typeof(TeamMemberDtlView).Module.Name, typeof(TeamMemberDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);

            //ModelBase _param = new ModelBase() { bData = team, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TEAMMEMBERDTL, bRowID = (pRecord as GetTeamListResult).RowId };

            //CreatePopup(typeof(TeamMemberDtlView), "TeamMemberDtl", _param, true, _param.bActionType);

            LoadTeamData();

        }


        #endregion


        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }


        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                try {
                    return _selectionChangedCommand ?? new RelayCommand<GetTeamListResult>((param) => OnSelectionChangedCommand(param));
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
                return null;
            }
        }

        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        public string DeptName {
            get { return (Team != null) ? ((IsChinese) ? Team.wDeptCName : Team.wDeptName) : ""; }
        }

        //public long TeamID { get; set; }
        private GetTeamListResult _team;
        public GetTeamListResult Team {
            get { return this._team; }
            set {
                Set(() => Team, ref _team, value);
                RaisePropertyChanged("Team");
                RaisePropertyChanged("VisReturnPanel");
                RaisePropertyChanged("TeamName");
                RaisePropertyChanged("DeptName");
                RaisePropertyChanged("DeptCode");
            }
        }

        private void OnSelectionChangedCommand(GetTeamListResult g) {
            try {
                Team = g;
                if (Team != null)
                    LoadTeamMembersData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        #region VisReturnPanel
        private Visibility _visReturnPanel;
        public Visibility VisReturnPanel {
            get {
                _visReturnPanel = (Team != null && Team.wName != null) ? Visibility.Visible : Visibility.Collapsed;
                return _visReturnPanel;
            }

        }
        #endregion

        #region Data Binding


        private ObservableCollection<GetTeamListResult> __CRMTeamData;
        public ObservableCollection<GetTeamListResult> CRMTeamData {
            get { return __CRMTeamData; }
            set { Set(() => CRMTeamData, ref __CRMTeamData, value); }
        }


        private ObservableCollection<GetTeamMemberListResult> __CRMTeamMembersData;
        public ObservableCollection<GetTeamMemberListResult> CRMTeamMembersData {
            get { return __CRMTeamMembersData; }
            set { Set(() => CRMTeamMembersData, ref __CRMTeamMembersData, value); }
        }


        #endregion





        #region Function
        private async void LoadTeamData() {

            IsBusy = true;
            try {

                GetTeamListRp _u = await _repository.GetTeamListAsync(new GetTeamListRt {
                    pTeamName = __spvm.wText1,
                    pDeptRID = Convert.ToInt64(string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? "0" : __spvm.UcList1VM.Key),
                    pStatus = __spvm.UcList2VM.Key,
                    pLineGrp = LoginInfo.wLineGrp
                });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    CRMTeamData = new ObservableCollection<GetTeamListResult>(_u.wLst);

                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                } else {
                    CRMTeamData = new ObservableCollection<GetTeamListResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadTeamMembersData() {


            IsBusy = true;
            try {


                GetTeamMemberListRp _u = await _repository.GetTeamMemberListAsync(new GetTeamMemberListRt { pTeamRid = Team.RowID.GetValueOrDefault() });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {

                    CRMTeamMembersData = new ObservableCollection<GetTeamMemberListResult>(_u.wLst);

                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                } else {
                    CRMTeamMembersData = new ObservableCollection<GetTeamMemberListResult>(_u.wLst);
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
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtCRMTeam
                        });
                    //__spvm.SearchPanelModel.Add(
                    //    new SearchPanelModel {
                    //        pControl = SearchControl.UcList1,
                    //        pSeq = 2,
                    //        pVisibility = true,
                    //        pParentPanel = ParentPanel.NormalPanel,
                    //        pText_Text = Lang.txtCRMDept
                    //    });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pUcList_ItemListName = Lang.txtCRMDept,
                            pVisibility = true,
                            pSeq = 2,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RollsMary.Share.Global.OptionLst.CRMDeptLst.OptionsAll,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                    //__spvm.SearchPanelModel.Add(
                    //    new SearchPanelModel {
                    //        pControl = SearchControl.Text3,
                    //        pSeq = 3,
                    //        pVisibility = true,
                    //        pParentPanel = ParentPanel.NormalPanel,
                    //        pText_Text = Lang.txtCRMDeptCode
                    //    });
                    //__spvm.SearchPanelModel.Add(
                    //    new SearchPanelModel {
                    //        pControl = SearchControl.Text4,
                    //        pSeq = 4,
                    //        pVisibility = true,
                    //        pParentPanel = ParentPanel.NormalPanel,
                    //        pText_Text = Lang.txtCRMCountry
                    //    });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.txtStatus,
                            pUcList_ItemList = Share.Global.OptionLst.wTeamStatusLst.Options,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ListBox
                        });
                }
                return __spvm;
            }
        }


        #endregion
    }


}
