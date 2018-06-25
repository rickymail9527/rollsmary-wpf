using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class StaffFollowLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            /*
			if (_UcPagerVM != null) {
				_UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
				_UcPagerVM.Cleanup();
			}
			if (_spvm != null) {
				_spvm.Cleanup();
			}
			*/
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StaffFollowLstViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        private int __tempRid = 1;
        #endregion private properties

        #region Constructor
        public StaffFollowLstViewModel(IAgentRepository pRepository) {
            _repository = pRepository;

        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcDepartment, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 2,
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.global_txtName
                    });
                    var _statusList = new List<Option>();
                    _statusList.Add(new Option() { Title = Lang.typeStatus_A, Key = "A" });
                    _statusList.Add(new Option() { Title = Lang.typeStatus_T, Key = "T" });
                    _statusList.Add(new Option() { Title = Lang.global_txtAll, Key = "" });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = _statusList });
                }
                return _spvm;
            }
        }

        private DataList<GetStaffFollowLstResult> __StaffFollowList = new DataList<GetStaffFollowLstResult>();
        public DataList<GetStaffFollowLstResult> StaffFollowList { get { return __StaffFollowList; } set { Set(() => StaffFollowList, ref __StaffFollowList, value); } }

        private GetStaffFollowLstResult __StaffFollowData = new GetStaffFollowLstResult();
        public GetStaffFollowLstResult StaffFollowData {
            get { return __StaffFollowData; }
            set {
                Set(() => StaffFollowData, ref __StaffFollowData, value);
                if (StaffFollowData != null) {
                    GetStaffFollowDtl(StaffFollowData.wUsrRid);
                }
            }
        }

        private DataList<GetStaffFollowDtlResult> __StaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();
        public DataList<GetStaffFollowDtlResult> StaffFollowDtlList { get { return __StaffFollowDtlList; } set { Set(() => StaffFollowDtlList, ref __StaffFollowDtlList, value); } }

        #endregion

        #region Command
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
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STAFFFOLLOWLST;
            TitleName = Lang.typeSTAFFFOLLOWLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadTeamList();
            //_spvm.UcList1VM.SelectedValue = "A";

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.STAFFFOLLOWDTL };

            CreatePage(typeof(StaffFollowDtlView).Module.Name, typeof(StaffFollowDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            base.Run_AddCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pParam.bActionType == ActionType.DELETE) {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                }
            } else {

            }
        }

        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;

                StaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();

                GetStaffFollowLstRt _rt = new GetStaffFollowLstRt();
                _rt.pUsrRid = 0;
                if (_spvm.UcDepartmentVM.SelectedTeamMember != null)
                    _rt.pUsrRid = _spvm.UcDepartmentVM.SelectedTeamMember.wUsrRID ?? 0;
                _rt.pDeptRid = _spvm.UcDepartmentVM.wDepartmentRid;
                _rt.pTeamRid = _spvm.UcDepartmentVM.wTeamRid;
                _rt.pUsrName = _spvm.wText1;
                _rt.pStatus = _spvm.UcList1VM.SelectedItem.Key;
                _rt.pLineGrp = LoginInfo.wLineGrp;

                GetStaffFollowLstRp _c = await _repository.GetStaffFollowLstAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        StaffFollowList = new DataList<GetStaffFollowLstResult>(_c.wLst);
                        //_UcPagerVM.RecordCount = AgentCategoryLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        StaffFollowList = new DataList<GetStaffFollowLstResult>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private async void GetStaffFollowDtl(long pUsrRid) {
            try {
                IsBusy = true;

                GetStaffFollowDtlRt _StaffFollowDtlRt = new GetStaffFollowDtlRt();
                _StaffFollowDtlRt.pUsrRid = pUsrRid;
                _StaffFollowDtlRt.pDeptRid = StaffFollowData.wDeptRid;
                _StaffFollowDtlRt.pTeamRid = StaffFollowData.wTeamRid;
                _StaffFollowDtlRt.pStatus = _spvm.UcList1VM.SelectedItem.Key == "" ? ' ' : _spvm.UcList1VM.SelectedItem.Key.ToCharArray()[0];
                _StaffFollowDtlRt.bPageNum = 1;
                _StaffFollowDtlRt.bPageSize = 999999;

                GetStaffFollowDtlRp _StaffFollowDtlRp = await _repository.GetStaffFollowDtlAsync(_StaffFollowDtlRt);
                if (_StaffFollowDtlRp.msg == "OK") {
                    if (_StaffFollowDtlRp.wRecordCount > 0) {
                        StaffFollowDtlList = new DataList<GetStaffFollowDtlResult>(_StaffFollowDtlRp.wLst);
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        StaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _StaffFollowDtlRp.msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            GetStaffFollowLstResult StaffFollowLstData = pRecord as GetStaffFollowLstResult;
            ModelBase _param = new ModelBase() { bData = StaffFollowLstData, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.STAFFFOLLOWLST, bRowID = StaffFollowLstData.wUsrRid };

            CreatePage(typeof(StaffFollowDtlView).Module.Name, typeof(StaffFollowDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }

        /*
		private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
			switch (e.PropertyName) {
				case "PageNum":
				case "PageSize":
					LoadData();
					break;
			}
		}
		*/
        #endregion

    }
}
