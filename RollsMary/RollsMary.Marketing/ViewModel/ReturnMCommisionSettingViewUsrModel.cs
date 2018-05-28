using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class ReturnMCommisionSettingUsrViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ReturnMCommisionSettingUsrViewModel>(TypeKey);
        }

        #region private properties
        private IMarketingRepository _repository;
        #endregion private properties


        public ReturnMCommisionSettingUsrViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.RETURNMCOMMISSIONSETTING_USR;
            ModuleTitle = Lang.typeRETURNMCOMMISSIONSETTING_USR_Core;
            TitleName = Lang.typeRETURNMCOMMISSIONSETTING_USR_Core;
            base.Set_ViewModel();
        }

        private bool _IstbTeamNameEnable;

        public bool IstbTeamNameEnable {
            get { return _IstbTeamNameEnable; }
            set {
                Set(() => IstbTeamNameEnable, ref _IstbTeamNameEnable, value);
                RaisePropertyChanged();
                RaisePropertyChanged("IstbTeamNameEnable");
            }
        }

        #region Command

        public override bool Before_SearchCommand() {
        //    SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            Load_Data();
            SearchStr = __spvm.GetSearchStr();

             if (UcDepartmentVM.SelectedDepartment != null) 
                  Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault());

              if (UcDepartmentVM.SelectedDepartment != null && UcDepartmentVM.SelectedTeam != null) 
                 Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault(), UcDepartmentVM.SelectedTeam.RowID);

            // DisplayUsrListData = new ObservableCollection<GetReturnMCommSetUsrResult>();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            __spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        //public override void Run_AddCommand() {
        //    base.Run_AddCommand();
        //}

        public override bool Before_SaveCommand() {
            if (ReturnMCommSetUsrData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        //private ICommand __DelCommand;

        //public ICommand DelCommand {
        //    get {
        //        if (__DelCommand == null) {
        //        //    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetReturnMCommSetResult)param));
        //        }
        //        return __DelCommand;
        //    }
        //}

        private ICommand _removeMember;
        public ICommand removeMember {
            get {
                if (_removeMember == null) {
                    _removeMember = new RelayCommand<GetReturnMCommSetUsrResult>((param) => RemoveMember(param));
                }
                return _removeMember;
            }
        }
        private ICommand _addMember;
        public ICommand addMember {
            get {
                if (_addMember == null) {
                    _addMember = new RelayCommand<GetReturnMCommSetUsrResult>((param) => AddMember(param));
                }
                return _addMember;
            }
        }

        #endregion

        #region Property
    

        private DataList<GetReturnMCommSetUsrResult> _ReturnMCommSetUsrData = null;

        public DataList<GetReturnMCommSetUsrResult> ReturnMCommSetUsrData {
            get { return _ReturnMCommSetUsrData; }
            set {
                Set(() => ReturnMCommSetUsrData, ref _ReturnMCommSetUsrData, value);
                //_UcPagerVM.PageNum = 1;
            }
        }

        private ObservableCollection<GetReturnMCommSetUsrResult> __DisplayUsrListData;
        public ObservableCollection<GetReturnMCommSetUsrResult> DisplayUsrListData {
            get { return __DisplayUsrListData; }
            set {
                Set(() => DisplayUsrListData, ref __DisplayUsrListData, value);
                RaisePropertyChanged("DisplayUsrListData");
            }
        }

        private UcDepartmentViewModel _UcDepartmentVM;
        public UcDepartmentViewModel UcDepartmentVM {
            get {
                //Load when using control
                if (_UcDepartmentVM == null) {
                    _UcDepartmentVM = new UcDepartmentViewModel();
                    _UcDepartmentVM.IsShowTeamMember = false;
                    _UcDepartmentVM.PropertyChanged += UcDepartmentVM_PropertyChanged;
                }
                return _UcDepartmentVM;
            }
        }

        private UcStaffViewModel _UcStaffVM;
        public UcStaffViewModel UcStaffVM {
            get {
                //Load when using control
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcStaffViewModel();
                    _UcStaffVM.PropertyChanged += UcStaffVM_PropertyChanged;
                }
                return _UcStaffVM;
            }
        }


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
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 2,
                        pVisibility = true,
                        pDateIsShowDate = false,
                        pDateIsShowYear = false,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wYearMth,
                    });
                }
                return __spvm;
            }
        }


        #endregion



        #region Method
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
            Load_Data();
        }

        public async void Load_Data() {
            try {
                IsBusy = true;
                GetReturnMCommSetUsrRt _rt = new GetReturnMCommSetUsrRt() {
                    pYearMth = __spvm.UcDateVM.wYearMth
            };

               string searchUserRowID =  __spvm.UcStaffVM.wDepositor;

                GetReturnMCommSetUsrRp _u = await _repository.GetReturnMCommSetUsr(_rt);

                if (_u.wRecordCount > 0) {
                    ReturnMCommSetUsrData = new DataList<GetReturnMCommSetUsrResult>(_u.wLst);
                    if(!string.IsNullOrEmpty(searchUserRowID))
                        ReturnMCommSetUsrData = new DataList<GetReturnMCommSetUsrResult>(ReturnMCommSetUsrData.Where(a => a.wCName.Contains(searchUserRowID)).ToList());


                    foreach (GetReturnMCommSetUsrResult data in ReturnMCommSetUsrData) {
                        Visibility DeleteVisibility = Visibility.Collapsed;
                        if (int.Parse(data.wYearMth.Substring(0,4)) == DateTime.Now.Year && int.Parse(data.wYearMth.Substring(4, 2)) > DateTime.Now.Month)
                            DeleteVisibility = Visibility.Visible;

                        data.DeleteVisibility = DeleteVisibility;
                    }

                } else {
                    ReturnMCommSetUsrData = new DataList<GetReturnMCommSetUsrResult>();
                }
            } finally {
                IsBusy = false;
            }
        }


        public async void Load_UserList(long DeptID = 0, long teamID = 0, string searchStr = "") {
                try {
                IsBusy = true;
                GetUsrFilterRt _rt = new GetUsrFilterRt() {
                    pName = searchStr,
                    pDeptRID = DeptID,
                    pTeamRid = teamID
                };

                GetUsrFilterRp _u = await _repository.GetUsrFilterAsync(_rt);

                if (_u.wRecordCount > 0) {
                    //convert the dataset to the same
                    List<GetUsrFilterResult> original_data = _u.wLst.ToList();
                    ObservableCollection<GetReturnMCommSetUsrResult> coonverted_dataList = new ObservableCollection<GetReturnMCommSetUsrResult>();
                    Visibility DeleteVisibility = Visibility.Collapsed;
                    Visibility AddVisibility = Visibility.Collapsed;
                    if (int.Parse(__spvm.UcDateVM.wYear) == DateTime.Now.Year && int.Parse(__spvm.UcDateVM.wMonth) > DateTime.Now.Month) {
                        DeleteVisibility = Visibility.Visible;
                        AddVisibility = Visibility.Visible;
                    }

                    foreach (GetUsrFilterResult data in original_data) {
                        GetReturnMCommSetUsrResult converted_data = new GetReturnMCommSetUsrResult() {
                            wYearMth = __spvm.UcDateVM.wYearMth,
                            wUsrRid = data.wUsrRID,
                            wUsrId = data.wUsrId,
                            wCName = data.wCName,
                            wCommRate = 0,
                            wStatus = "A",
                            wUpdBy = 0,
                            wUpdDt = DateTime.Now,
                            DeleteVisibility = DeleteVisibility,
                            AddVisibility = AddVisibility,
                            RowID = 0
                        };
                        coonverted_dataList.Add(converted_data);
                    }

                    //filter existing data
                    if (ReturnMCommSetUsrData != null)
                    foreach(GetReturnMCommSetUsrResult data in coonverted_dataList.ToList()) {
                        if (ReturnMCommSetUsrData.Where(a => a.wUsrId == data.wUsrId).Count() > 0)
                            coonverted_dataList.Remove(data);
                    }

                    DisplayUsrListData = coonverted_dataList;
                } else {
                    DisplayUsrListData = new DataList<GetReturnMCommSetUsrResult>();
                }
            } finally {
                IsBusy = false;
            }

        }

        private void Save_Data() {
            try {
                IsBusy = true;
                DataList<GetReturnMCommSetUsrResult> UpdateData = ReturnMCommSetUsrData.GetChange();
                foreach (var item in UpdateData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                }
                UpdateData.OrderBy(a => a.RecordState);

                SetReturnMCommSetUsrRp _u = _repository.SetEReturnMCommSetUsr(new SetReturnMCommSetUsrRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

                if (_u.msg == "OK") {
                    Load_Data();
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

        private void UcDepartmentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedDepartment":
                   Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault());
                    break;

                case "SelectedTeam":
                      Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault(), UcDepartmentVM.SelectedTeam.RowID);
                    break;
            }
        }

        private void UcStaffVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "UsrData":
                    if (UcStaffVM.UsrData != null) {
                        string searchstring = UcStaffVM.UsrData.wCName;
                        Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault(), UcDepartmentVM.SelectedTeam.RowID, searchstring);
                    }
                    else
                        Load_UserList(UcDepartmentVM.SelectedDepartment.KeyID.GetValueOrDefault(), UcDepartmentVM.SelectedTeam.RowID, "");
                    break;
            }
        }

        private void RemoveMember(GetReturnMCommSetUsrResult pRecord) {
            try {
                DisplayUsrListData.Add(pRecord);
                ReturnMCommSetUsrData.Remove(pRecord);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddMember(GetReturnMCommSetUsrResult pRecord) {
            try {
                DisplayUsrListData.Remove(pRecord);
                ReturnMCommSetUsrData.Insert(0, pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        #endregion


    }
}
