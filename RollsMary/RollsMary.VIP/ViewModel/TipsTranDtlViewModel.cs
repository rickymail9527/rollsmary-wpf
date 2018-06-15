using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Input;
using RollsMary.Base.BaseService;


namespace RollsMary.VIP.ViewModel {
    public class TipsTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TipsTranLstViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        public TipsTranDtlViewModel(IVipRepository pRepository) {
            __repository = pRepository;
        }

        #region "private properties"
        private IVipRepository __repository;

        #endregion "private properties"

        private GetTipsTranFilterResult _DataSet_TipsTran;
        public GetTipsTranFilterResult DataSet_TipsTran {
            get {
                if (_DataSet_TipsTran == null) _DataSet_TipsTran = new GetTipsTranFilterResult();
                return _DataSet_TipsTran;
            }
            set {
                if (_DataSet_TipsTran == null) _DataSet_TipsTran = new GetTipsTranFilterResult();
                Set(() => DataSet_TipsTran, ref _DataSet_TipsTran, value);
                RaisePropertyChanged("DataSet_TipsTran");
            }
        }

        private ObservableCollection<GetAgentByAgentCode_UserControlResult> _DataSet_TipsTranAgentLst;
        public ObservableCollection<GetAgentByAgentCode_UserControlResult> DataSet_TipsTranAgentLst {
            get {
                if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
                return _DataSet_TipsTranAgentLst;
            }
            set {
                if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
                Set(() => DataSet_TipsTranAgentLst, ref _DataSet_TipsTranAgentLst, value);
                RaisePropertyChanged("DataSet_TipsTranAgentLst");
            }
        }

        private ObservableCollection<GetUsrResult> _DataSet_TipsTranUserLst;
        public ObservableCollection<GetUsrResult> DataSet_TipsTranUserLst {
            get {
                if (_DataSet_TipsTranUserLst == null) _DataSet_TipsTranUserLst = new ObservableCollection<GetUsrResult>();
                return _DataSet_TipsTranUserLst;
            }
            set {
                if (_DataSet_TipsTranUserLst == null) _DataSet_TipsTranUserLst = new ObservableCollection<GetUsrResult>();
                Set(() => DataSet_TipsTranUserLst, ref _DataSet_TipsTranUserLst, value);
                RaisePropertyChanged("DataSet_TipsTranUserLst");
            }
        }




        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private UcStaffViewModel _UcStaffVM;
        public UcStaffViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcStaffViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }




        private ICommand __AddTipsTranUsrCommand;
        public ICommand AddTipsTranUsrCommand {
            get {
                if (__AddTipsTranUsrCommand == null) {
                    __AddTipsTranUsrCommand = new RelayCommand<object>((param) => AddTipsTranUsrCommandAction());
                }
                return __AddTipsTranUsrCommand;
            }
        }

        private ICommand __AddTipsTranAgentCommand;
        public ICommand AddTipsTranAgentCommand {
            get {
                if (__AddTipsTranAgentCommand == null) {
                    __AddTipsTranAgentCommand = new RelayCommand<object>((param) => AddTipsTranAgentCommandAction());
                }
                return __AddTipsTranAgentCommand;
            }
        }

        private ICommand _RemoveUserCommand;
        public ICommand RemoveUserCommand {
            get {
                if (_RemoveUserCommand == null) {
                    _RemoveUserCommand = new RelayCommand<GetUsrResult>((param) => RemoveUserCommandAction(param));
                }
                return _RemoveUserCommand;
            }
        }

        private ICommand _RemoveAgentCommand;
        public ICommand RemoveAgentCommand {
            get {
                if (_RemoveAgentCommand == null) {
                    _RemoveAgentCommand = new RelayCommand<GetAgentByAgentCode_UserControlResult>((param) => RemoveAgentCommandAction(param));
                }
                return _RemoveAgentCommand;
            }
        }





        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TIPSTRANDTL;
            ModuleTitle = Lang.txtCreateTipsTranRecord;
            TitleName = Lang.txtCreateTipsTranRecord;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);

            if (ParamIn.bActionType == ActionType.INSERT) {
                DataSet_TipsTran = new GetTipsTranFilterResult() {
                    wCurDateTime = DateTime.Now,
                    wUpdDt = DateTime.Now
                };
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                if(ParamIn.bData is GetTipsTranFilterResult) {
                    DataSet_TipsTran = ParamIn.bData as GetTipsTranFilterResult;

                    if(DataSet_TipsTran.wAgentLstData != null)
                    foreach(GetTipsTranFilterAgentLst data in DataSet_TipsTran.wAgentLstData) {
                        GetAgentByAgentCode_UserControlResult converted = new GetAgentByAgentCode_UserControlResult() {
                            wAgentCodeIn = data.wAgentCodeIn,
                            wAgentCode = data.wAgentCode,
                            wCName = data.wCName
                        };
                        DataSet_TipsTranAgentLst.Add(converted);
                    }

                    if (DataSet_TipsTran.wUsrLstData != null)
                        foreach (GetTipsTranFilterUsrLst data in DataSet_TipsTran.wUsrLstData) {
                        GetUsrResult converted = new GetUsrResult() {
                            RowID =  data.wRowID,
                            wCName = data.wCName,
                            wName = data.wName,
                            wTitle = data.wTitle
                           
                        };
                        DataSet_TipsTranUserLst.Add(converted);
                    }


                }
            }

           // LoadData();
            base.Preload();
        }



        public override void Run_SearchCommand() {
          //  LoadData(true);
            base.Run_SearchCommand();
        }
        #endregion

        #region "private function"
        //private async void LoadData(bool isSearch = false) {

        //    try {
        //        IsBusy = true;

        //        GetTipsTranFilterRt _rt = new GetTipsTranFilterRt() {
        //            wYearMth = null,
        //            wRefNo = null,
        //            wRegion = null,
        //            wTipsTranAgentID = 0,
        //            wTipsTranUsrID = 0,
        //            wStatus = null
        //        };
        //        //if (isSearch) {
        //        //    string search_YearMth = string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth) ? null : _spvm.UcDateVM.wYearMth;
        //        //    //string search_RefNo = string.IsNullOrEmpty(_spvm.wText2) ? null : _spvm.UcDateVM.wYearMth;
        //        //    string search_RefNo = string.IsNullOrEmpty(_spvm.wText2) ? null : _spvm.wText2;
        //        //    string search_Region = string.IsNullOrEmpty(_spvm.UcList2VM.SelectedValue) ? null : _spvm.UcList2VM.SelectedValue;
        //        //    string search_AgentID = string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCodeIn) ? "0" : _spvm.UcAgentCodeVM.wAgentCodeIn;
        //        //    string search_UserID = string.IsNullOrEmpty(_spvm.UcStaffVM.wUsrRid) ? "0" : _spvm.UcStaffVM.wUsrRid;
        //        //    string search_Status = string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue) ? null : _spvm.UcList1VM.SelectedValue;

        //        //    _rt.wYearMth = search_YearMth;
        //        //    _rt.wRefNo = search_RefNo;
        //        //    _rt.wRegion = search_Region;
        //        //    _rt.wTipsTranAgentID = Int32.Parse(search_AgentID);
        //        //    _rt.wTipsTranUsrID = Int32.Parse(search_UserID);
        //        //    _rt.wStatus = search_Status;
        //        //}



        //        GetTipsTranFilterRp _rp = await __repository.GetTipsTranFilter(_rt);
        //        if (_rp.msg == "OK") {
        //            if (_rp.wRecordCount > 0) {
        //                DataSet_TipsTran = new ObservableCollection<GetTipsTranFilterResult>(_rp.wLst);
        //            } else {
        //                if (DataSet_TipsTran != null) {
        //                    DataSet_TipsTran.Clear();
        //                }
        //                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //            }
        //        } else {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
        //        }
        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
        //    } finally {
        //        IsBusy = false;
        //    }

        //}

        private void AddTipsTranUsrCommandAction() {
            GetUsrResult selectedUsrRowID = UcStaffVM.UsrData;
            if (selectedUsrRowID != null) {
                if (DataSet_TipsTranUserLst.Where(a => a.RowID == selectedUsrRowID.RowID).Count() == 0)
                    DataSet_TipsTranUserLst.Add(selectedUsrRowID);
            }
        }

        private void AddTipsTranAgentCommandAction() {
            GetAgentByAgentCode_UserControlResult data = UcAgentVM.AgentData;
            if (data != null) {
                if (DataSet_TipsTranAgentLst.Where(a => a.RowID == data.RowID).Count() == 0)
                    DataSet_TipsTranAgentLst.Add(data);
            }
        }

        private void RemoveUserCommandAction(GetUsrResult pRecord) {
            try {
                DataSet_TipsTranUserLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void RemoveAgentCommandAction(GetAgentByAgentCode_UserControlResult pRecord) {
            try {
                DataSet_TipsTranAgentLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }



        #endregion
    }
}
