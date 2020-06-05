using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class KPITeamTargetSettingViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleTargetLstViewModel>(TypeKey);
        }

        private MarketingRepository _repository = new MarketingRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.KPITEAMTARGETLST;
            base.TitleName = Lang.typeKPITEAMTARGETLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetKPITeamTargetLstResult> _GetKPITeamTargetLstResult;
        public ObservableCollection<GetKPITeamTargetLstResult> GetKPITeamTargetLstResult { get { return _GetKPITeamTargetLstResult; } set { Set(() => GetKPITeamTargetLstResult, ref _GetKPITeamTargetLstResult, value); } }

        //Search Panel Binding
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

        private bool _IsEnableAdd {
            get {
                return !string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key) &&
                    !string.IsNullOrEmpty(_spvm.UcList1VM.SelectedItem.Key) &&
                    !string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth) &&
                    _spvm.UcDepartmentVM.wDepartmentRid != 0;
            }
        }

        //Command Function
        //Just override the command which you use.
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
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {


            //Check_ActionCodeProcess("INSERT", new ModelBase() {
            //    bData = new GetKPITeamTargetLstRt {
            //        pDeptRID = _spvm.UcDepartmentVM.wDepartmentRid,
            //        pYearMth = _spvm.UcDateVM.wYearMth

            //    },
            //    bActionType = ActionType.INSERT
            //});

            CreatePage(typeof(KPITeamTargetSettingDtlView).Module.Name, typeof(KPITeamTargetSettingDtlView).FullName, ViewModelCode.KPITEAMTARGETDTL, new ModelBase() {
                bData = new GetKPITeamTargetLstRt {
                    pDeptRID = _spvm.UcDepartmentVM.wDepartmentRid,
                    pYearMth = _spvm.UcDateVM.wYearMth

                },
                bActionType = ActionType.INSERT
            });

            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRoleTargetLst_ByHeaderResult>(pListView);
        //}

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

        #region Function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetKPITeamTargetLstRt _rt = new GetKPITeamTargetLstRt() {
                    pDeptRID = _spvm.UcDepartmentVM.wDepartmentRid,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetKPITeamTargetLstRp _u = await _repository.GetKPITeamTargetLstAsync(_rt);
                //_ucCustomerLstVM.wAgentCodeIn = _ucAgentVM.wAgentCodeIn;
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetKPITeamTargetLstResult = new ObservableCollection<GetKPITeamTargetLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = GetKPITeamTargetLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (GetKPITeamTargetLstResult != null)
                            GetKPITeamTargetLstResult.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        private void EditData(object pRecord) {
            var _r = ((GetKPITeamTargetLstResult)pRecord);
            Check_ActionCodeProcess("EDIT", new ModelBase() {
                bData = new GetKPITeamTargetLstRt { pDeptRID = _r.wDeptRid, pYearMth = _r.wYearMth },
                bActionType = ActionType.EDIT
            });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == ViewModelCode.ROLETARGETDTL) {
                switch (pActionType) {
                    case "UPDATE":
                        ImportData();
                        break;
                }
            } else {
                CreatePage(typeof(KPITeamTargetSettingDtlView).Module.Name, typeof(KPITeamTargetSettingDtlView).FullName, ViewModelCode.KPITEAMTARGETDTL, pParam, pParam.bActionType);
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void SetInitSearchPanel() {
            //_spvm.UcDepartmentVM.PropertyChanged += UcDepartmentVM_PropertyChanged;
            //_spvm.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
            //_spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            //_spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

            // 部門, 小組, 組員
            _spvm.UcDepartmentVM.wDepartmentRid = 0;
            _spvm.UcDepartmentVM.IsShowTeamMember = false;
            _spvm.UcDepartmentVM.IsShowDepartment = true;
            _spvm.UcDepartmentVM.IsShowTeam = false;

            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
        }

        //private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedItem":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedItem":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wYearMth":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcDepartmentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wDepartmentRid":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        private void OnImportCommand() {
            Check_ActionCodeProcess("UPDATE", new ModelBase() {
                bActionType = ActionType.UPDATE
            }, ViewModelCode.ROLETARGETDTL);
        }

        private async void ImportData() {
            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.

            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                IsBusy = true;
                try {
                    List<KPITeamTargetSetImportModel> _import = await Task.Run(() => Utils.ImportFromExcelWithModelDesc<KPITeamTargetSetImportModel>(file));
                    List<GetKPITeamTargetDtlResult> _list = new List<GetKPITeamTargetDtlResult>();

                    foreach (var item in _import) {

                        GetKPITeamTargetDtlResult data = new GetKPITeamTargetDtlResult() {
                            RowID = 0,
                            wGroupID = item.wGroupID,
                            wYearMth = item.wYearMth,
                            wDeptRid = item.wDeptRid,
                            wPoint = item.wPoint,
                            wAmount = item.wAmount,
                            wTarget = item.wTarget,
                            wTeamRid = _spvm.UcDepartmentVM.AllTeamResult.Where(m => m.wName == item.wTeamName).Select(s => s.RowID).FirstOrDefault(),
                            wType = item.wType,
                            wStatus = 'A',
                            wUpdBy = UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wKPIType = "RollComm_MD",
                            RecordState = "I"
                        };
                        _list.Add(data);
                    }

                    if (!Validation(_list)) {
                        return;
                    }

                    SetKPITeamTargetRp _u = await _repository.SetKPITeamTargetAsync(new SetKPITeamTargetRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pData = _list.OrderBy(o => o.RecordState).ToArray()
                    });

                    if (_u.ErrCode == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        LoadData();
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

        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}"
                                                , "ExKPITeamTargetCommSet_Template"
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

        private bool Validation(List<GetKPITeamTargetDtlResult> _lst) {
            Dictionary<string, bool> _toChk = new Dictionary<string, bool>();
            //_toChk.Add(string.Format("{0} {1}", Lang.global_txtTeam, Lang.global_txtIsRequired), _lst.Any(o => o.wTeamRid == 0));
            _toChk.Add(string.Format("{0} {1}", Lang.txtDepartment, Lang.global_txtIsRequired), _lst.Any(o => o.wDeptRid == 0));
            _toChk.Add(string.Format("{0} {1}", Lang.txtGroupID, Lang.global_txtIsRequired), _lst.Any(m => string.IsNullOrEmpty(m.wGroupID)));
            _toChk.Add(string.Format("{0} {1}", Lang.wRole, Lang.txtTargetType), _lst.Any(m => string.IsNullOrEmpty(m.wType)));

            return DoValidation(_toChk);
        }

        #endregion

    }
}