using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class DepartmentTeamLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DepartmentTeamLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties


        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    //_UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        public DepartmentTeamLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DEPARTMENTTEAMLST;
            ModuleTitle = "DEPARTMENTTEAMLST";
            TitleName = Lang.typeDEPARTMENTTEAMLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadDepartmentTeamData();
            base.Preload();
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> _regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this._regionLst; }
            set {
                Set(() => RegionLst, ref _regionLst, value);
                RaisePropertyChanged("RegionLst");
            }
        }

        private ObservableCollection<Option> _departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return this._departmentLst; }
            set {
                Set(() => DepartmentLst, ref _departmentLst, value);
                RaisePropertyChanged("DepartmentLst");
            }
        }

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }
        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadDepartmentTeamData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            _UcPagerVM.PageNum = 1;
            //LoadDepartmentTeamData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = DepartmentTeamData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.DEPARTMENTTEAMLST };
            CreatePopup(typeof(DepartmentTeamDtlView), "", _param, true, ActionType.INSERT);
            LoadDepartmentTeamData();
            base.Run_AddCommand();
        }

        #endregion

        #region GirdCommand

        #region EditDepartmentTeamCommand
        private ICommand _editDepartmentTeam;
        public ICommand editDepartmentTeam {
            get {
                if (_editDepartmentTeam == null) {
                    _editDepartmentTeam = new RelayCommand<object>((param) => EditDepartmentTeam(param));
                }
                return _editDepartmentTeam;
            }
        }
        private void EditDepartmentTeam(object pRecord) {
            GetDepartmentTeamResult result = pRecord as GetDepartmentTeamResult;

            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.DEPARTMENTTEAMLST };

            CreatePopup(typeof(DepartmentTeamDtlView), "", _param, true, ActionType.UPDATE);
            LoadDepartmentTeamData();
        }
        #endregion

        #region RemoveDepartmentTeamCommand
        private ICommand _removeDepartmentTeam;
        public ICommand removeDepartmentTeam {
            get {
                if (_removeDepartmentTeam == null)
                    _removeDepartmentTeam = new RelayCommand<object>((param) => RemoveDepartmentTeam(param));
                return _removeDepartmentTeam;
            }
        }

        private void RemoveDepartmentTeam(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                IsBusy = true;
                try {
                    GetDepartmentTeamResult result = pRecord as GetDepartmentTeamResult;
                    List<SetDepartmentTeamResult> list = new List<SetDepartmentTeamResult>();
                    list.Add(
                        new SetDepartmentTeamResult {
                            RowID = result.RowID,
                            wStatus = 'A',
                            wUpdBy = base.UpdateUserRid ?? 0
                        });
                    SetDepartmentTeamRt rt = new SetDepartmentTeamRt();
                    rt.bIp = LoginInfo.wCurrentIp;
                    rt.pLst = list.ToArray();
                    rt.bActionType = 'D';
                    _repository.SetDepartmentTeam(rt, ActionType.DELETE);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Department Team Delete", ex.Message));
                } finally {
                    IsBusy = false;
                }
            }
            LoadDepartmentTeamData();
        }
        #endregion

        #endregion

        #endregion

        #region Data Binding
        private ObservableCollection<GetDepartmentTeamResult> __DepartmentTeamData;
        public ObservableCollection<GetDepartmentTeamResult> DepartmentTeamData {
            get { return __DepartmentTeamData; }
            set { Set(() => DepartmentTeamData, ref __DepartmentTeamData, value); }
        }
        #endregion

        #region Function
        private async void LoadDepartmentTeamData() {

            IsBusy = true;
            try {
                GetDepartmentTeamRt _rt = new GetDepartmentTeamRt() {
                    wCode = string.IsNullOrEmpty(__spvm.wText1) ? "" : __spvm.wText1,
                    wName = string.IsNullOrEmpty(__spvm.wText2) ? "" : __spvm.wText2,
                    wDepartment = string.IsNullOrEmpty(__spvm.UcList1VM.Key) || __spvm.UcList1VM.Key == "0" ? "" : __spvm.UcList1VM.Key,
                    wStatus = string.IsNullOrEmpty(__spvm.UcList3VM.Key) ? "" : __spvm.UcList3VM.Key,
                    wRegion = "",
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetDepartmentTeamRp _u = await _repository.GetDepartmentTeamAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetDepartmentTeamResult[] _lst = _u.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wDepartment_DESC|") == 0) { //wDepartment
                                _lst = _lst.OrderByDescending(s => s.wDepartment).ToArray();
                            } else if (_sort.IndexOf("|wDepartment|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDepartment).ToArray();
                            } else if (_sort.IndexOf("|wRegion_DESC|") == 0) {//wRegion
                                _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wRegion|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            }
                        }

                        DepartmentTeamData = new ObservableCollection<GetDepartmentTeamResult>(_lst);
                        _UcPagerVM.RecordCount = DepartmentTeamData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (DepartmentTeamData != null)
                            DepartmentTeamData.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void LoadDepartmentData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> departmentList = new ObservableCollection<Option>();
                GetDepartmentRp _u = _repository.GetDepartment();
                departmentList.Add(new Option { Title = string.Empty, Key = " " });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetDepartmentResult result in _u.wLst)
                        departmentList.Add(new Option { Title = result.wCName, Key = result.wCName.ToString() });
                }
                DepartmentLst = departmentList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRegionData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> regionList = new ObservableCollection<Option>();
                GetLookupByLangCdRp _u = _repository.GetLookupByLangCd(new GetCounterRt() { bIp = LoginInfo.wCurrentIp });
                regionList.Add(new Option { Title = string.Empty, Key = " " });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetLookupByLangCdResult result in _u.wLst.Where(x => x.wType.Equals("REGION")))
                        regionList.Add(new Option { Title = result.wCode, Key = result.wCode.ToString() });
                }
                RegionLst = regionList;

                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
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

                    LoadDepartmentData();
                    LoadRegionData();

                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.Text1,
                       pSeq = 1,
                       pVisibility = true,
                       pParentPanel = ParentPanel.NormalPanel,
                       pText_Text = Lang.wCode

                   });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text2,
                           pSeq = 2,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pText_Text = Lang.wName

                       });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wDepartment,
                            pUcList_ItemList = DepartmentLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList2,
                          pSeq = 4,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemListName = Lang.wStatus,
                          pUcList_ItemList = CRMStatusOptionLst.Options,
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox

                      });
                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList3,
                         pSeq = 5,
                         pVisibility = true,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemListName = Lang.wRegion,
                         pUcList_ItemList = RegionLst.ToList(),
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox

                     });
                }
                return __spvm;
            }
        }
        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadDepartmentTeamData();
                    break;
            }
        }

        #endregion
    }

}
