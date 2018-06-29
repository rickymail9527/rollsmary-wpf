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
using RollsMary.Share.Global;
using RollsMary.Share.Models;

namespace RollsMary.VIP.ViewModel {
    public class RollTranInTouchDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollTranInTouchDtlViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        public RollTranInTouchDtlViewModel(IVipRepository pRepository) {
            __repository = pRepository;
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
       //     Del_Data();
            base.Run_DelCommand();
        }

        #region "private properties"
        private IVipRepository __repository;
        #endregion "private properties"


        #region Dataset
        private GetTipsTranFilterResult _DataSet_RollTran;
        public GetTipsTranFilterResult DataSet_RollTran {
            get {
                if (_DataSet_RollTran == null) _DataSet_RollTran = new GetTipsTranFilterResult();
                return _DataSet_RollTran;
            }
            set {
                if (_DataSet_RollTran == null) _DataSet_RollTran = new GetTipsTranFilterResult();
                Set(() => DataSet_RollTran, ref _DataSet_RollTran, value);
                RaisePropertyChanged("DataSet_RollTran");
            }
        }


        private GetVIPRollTranInTouchResult _DataSet_RollTranInTouch;
        public GetVIPRollTranInTouchResult DataSet_RollTranInTouch {
            get {
                if (_DataSet_RollTranInTouch == null) _DataSet_RollTranInTouch = new GetVIPRollTranInTouchResult();
                return _DataSet_RollTranInTouch;
            }
            set {
                if (_DataSet_RollTranInTouch == null) _DataSet_RollTranInTouch = new GetVIPRollTranInTouchResult();
                Set(() => DataSet_RollTranInTouch, ref _DataSet_RollTranInTouch, value);
                RaisePropertyChanged("DataSet_RollTranInTouch");
            }
        }


        private List<GetVIPInTouchAgentIdentityResult> _DataSet_InTouchAgentIdentity;
        public List<GetVIPInTouchAgentIdentityResult> DataSet_InTouchAgentIdentity {
            get {
                if (_DataSet_InTouchAgentIdentity == null) _DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
                return _DataSet_InTouchAgentIdentity;
            }
            set {
                if (_DataSet_InTouchAgentIdentity == null) _DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
                Set(() => DataSet_InTouchAgentIdentity, ref _DataSet_InTouchAgentIdentity, value);
                RaisePropertyChanged("DataSet_InTouchAgentIdentity");
            }
        }

        private List<GetVIPServiceStaffResult> _DataSet_Staff;
        public List<GetVIPServiceStaffResult> DataSet_Staff {
            get {
                if (_DataSet_Staff == null) _DataSet_Staff = new List<GetVIPServiceStaffResult>();
                return _DataSet_Staff;
            }
            set {
                if (_DataSet_Staff == null) _DataSet_Staff = new List<GetVIPServiceStaffResult>();
                Set(() => DataSet_Staff, ref _DataSet_Staff, value);
                RaisePropertyChanged("DataSet_Staff");
            }
        }

        private ObservableCollection<GetUsrResult> _DataSet_UserLst;
        public ObservableCollection<GetUsrResult> DataSet_UserLst {
            get {
                if (_DataSet_UserLst == null) _DataSet_UserLst = new ObservableCollection<GetUsrResult>();
                return _DataSet_UserLst;
            }
            set {
                if (_DataSet_UserLst == null) _DataSet_UserLst = new ObservableCollection<GetUsrResult>();
                Set(() => DataSet_UserLst, ref _DataSet_UserLst, value);
                RaisePropertyChanged("DataSet_UserLst");
            }
        }

        #endregion

        //private ObservableCollection<GetAgentByAgentCode_UserControlResult> _DataSet_TipsTranAgentLst;
        //public ObservableCollection<GetAgentByAgentCode_UserControlResult> DataSet_TipsTranAgentLst {
        //    get {
        //        if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
        //        return _DataSet_TipsTranAgentLst;
        //    }
        //    set {
        //        if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
        //        Set(() => DataSet_TipsTranAgentLst, ref _DataSet_TipsTranAgentLst, value);
        //        RaisePropertyChanged("DataSet_TipsTranAgentLst");
        //    }
        //}


        private bool _EditMode = false;
        public bool EditMode {
            get { return _EditMode; }
            set {
                Set(() => EditMode, ref _EditMode, value);
                RaisePropertyChanged("EditMode");
            }
        }

        private UcAgentViewModel _UcAgentVMSearch;
        public UcAgentViewModel UcAgentVMSearch {
            get {
                if (_UcAgentVMSearch == null) {
                    _UcAgentVMSearch = new UcAgentViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                }
                return _UcAgentVMSearch;
            }
            set {
                Set(() => UcAgentVMSearch, ref _UcAgentVMSearch, value);
            }
        }


       

        private UcStaffViewModel _UcStaffVMSearch;
        public UcStaffViewModel UcStaffVMSearch {
            get {
                if (_UcStaffVMSearch == null) {
                    _UcStaffVMSearch = new UcStaffViewModel();
                }
                return _UcStaffVMSearch;
            }
            set {
                Set(() => UcStaffVMSearch, ref _UcStaffVMSearch, value);
            }
        }

        private UcListV2ViewModel __InTouchAgentIdentity;
        public UcListV2ViewModel InTouchAgentIdentity {
            get {
                if (__InTouchAgentIdentity == null) {
                    __InTouchAgentIdentity = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.InTouchIdentityOptList.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.global_txtAgentIdentity,
                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }
                if (__InTouchAgentIdentity != null) {
                    __InTouchAgentIdentity.PropertyChanged -= __InTouchAgentIdentity_PropertyChanged;
                    __InTouchAgentIdentity.PropertyChanged += __InTouchAgentIdentity_PropertyChanged;
                }

                return __InTouchAgentIdentity;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        private void __InTouchAgentIdentity_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && sender is UcListV2ViewModel) {
                        UcListV2ViewModel _m = (UcListV2ViewModel)sender;
                        __InTouchAgentIdentity.SelectItemStr = __InTouchAgentIdentity.SelectItemStr + "\n" + _m.SelectedItem;

                    }
                    break;
                default:
                    break;
            }
        }



        private ICommand __AddUsrCommand;
        public ICommand AddUsrCommand {
            get {
                if (__AddUsrCommand == null) {
                    __AddUsrCommand = new RelayCommand<object>((param) => AddUsrCommandAction());
                }
                return __AddUsrCommand;
            }
        }


        private ICommand _RemoveUsrCommand;
        public ICommand RemoveUsrCommand {
            get {
                if (_RemoveUsrCommand == null) {
                    _RemoveUsrCommand = new RelayCommand<GetUsrResult>((param) => RemoveUserCommandAction(param));
                }
                return _RemoveUsrCommand;
            }
        }


        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROLLTRANINTOUCHDTL;
            ModuleTitle = Lang.txtCreateTipsTranRecord;
            TitleName = Lang.txtCreateTipsTranRecord;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Load_Data(99000000010101);
            // Run_Base_Command(CommandLst.SearchCommand);

            //if (ParamIn.bActionType == ActionType.INSERT) {
            //    DataSet_TipsTran = new GetTipsTranFilterResult() {
            //        wCurDateTime = DateTime.Now,
            //        wUpdDt = DateTime.Now
            //    };
            //    EditMode = false;
            //} else if (ParamIn.bActionType == ActionType.UPDATE) {
            //    if (ParamIn.bData is GetTipsTranFilterResult) {
            //        DataSet_TipsTran = ParamIn.bData as GetTipsTranFilterResult;
            //        DataSet_TipsTran_Original = ParamIn.bData as GetTipsTranFilterResult;

            //        if (DataSet_TipsTran.wAgentLstData != null)
            //            foreach (GetTipsTranFilterAgentLst data in DataSet_TipsTran.wAgentLstData) {
            //                GetAgentByAgentCode_UserControlResult converted = new GetAgentByAgentCode_UserControlResult() {
            //                    wAgentCodeIn = data.wAgentCodeIn,
            //                    wAgentCode = data.wAgentCode,
            //                    wCName = data.wCName
            //                };
            //                DataSet_TipsTranAgentLst.Add(converted);
            //            }

            //        if (DataSet_TipsTran.wUsrLstData != null)
            //            foreach (GetTipsTranFilterUsrLst data in DataSet_TipsTran.wUsrLstData) {
            //                GetUsrResult converted = new GetUsrResult() {
            //                    RowID = data.wRowID,
            //                    wCName = data.wCName,
            //                    wName = data.wName,
            //                    wTitle = data.wTitle

            //                };
            //                DataSet_TipsTranUserLst.Add(converted);
            //            }
            //    }
            //    EditMode = true;

            //    UcStaffVMDepositor.wDepositor = DataSet_TipsTran.wTranByCName;
            //    UcStaffVMDepositor.wUsrRid = DataSet_TipsTran.wTranByUsrID;

            //    UcStaffVMManager.wDepositor = DataSet_TipsTran.wCrtByCName;
            //    UcStaffVMManager.wUsrRid = DataSet_TipsTran.wCrtByUsrID;

            // RaisePropertyChanged("UcStaffVMDepositor");
            //}

            // LoadData();
            //base.Preload();
        }

        public override void Run_SearchCommand() {
            //LoadData(true);
            base.Run_SearchCommand();
        }
        #endregion

        private async void Load_Data(long wRollTranInTouchRollId) {
            try {
                IsBusy = true;
                GetVIPRollTranInTouchRt _rt = new GetVIPRollTranInTouchRt() {
                    pRowID = wRollTranInTouchRollId
                };

                GetVIPRollTranInTouchRp _rp = await __repository.GetVIPRollTranInTouchAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wRollTranInTouch != null) {
                        DataSet_RollTranInTouch = _rp.wRollTranInTouch;
                        DataSet_InTouchAgentIdentity = _rp.wAgentIdentityLst.ToList();
                        DataSet_Staff = _rp.wStaffLst.ToList();
                        SetFormData();
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #region "private function"
        private void Save_Data() {
            try {
                IsBusy = true;

                DataSet_RollTranInTouch.wIsAPI = 'F';
                DataSet_RollTranInTouch.wCompNo = LoginInfo.wCompNo;
                DataSet_RollTranInTouch.wLatitude = 0;
                DataSet_RollTranInTouch.wLongitude = 0;
                DataSet_RollTranInTouch.wPublicIP = "";
                DataSet_RollTranInTouch.wUpdBy = UpdateUserRid ?? 0;

                //update staff list
                DataSet_Staff = new List<GetVIPServiceStaffResult>();
                foreach (GetUsrResult user in DataSet_UserLst) {
                    GetVIPServiceStaffResult data = new GetVIPServiceStaffResult() {
                        RowID = 0,
                        wTableRid = DataSet_RollTranInTouch.RowID,
                        wTableName = "eVIPRollTranInTouch",
                        wUsrRID = user.RowID
                    };
                    DataSet_Staff.Add(data);
                }

                //update agent identity list
                DataSet_InTouchAgentIdentity = new List<GetVIPInTouchAgentIdentityResult>();
                List<string> AgentIdentityLst = InTouchAgentIdentity.SelectItemStr.Split('\n').ToList();
                foreach(string AgentIdentity in AgentIdentityLst) {
                    if (string.IsNullOrEmpty(AgentIdentity)) break;
                    string AgentIdentityKey = InTouchIdentityOptList.Options.Where(a => a.Title == AgentIdentity).Select(a => a.Key).FirstOrDefault();
                    GetVIPInTouchAgentIdentityResult data = new GetVIPInTouchAgentIdentityResult() {
                        RowID = 0,
                        wTableRid = DataSet_RollTranInTouch.RowID,
                        wTableName = "eVIPRollTranInTouch",
                        wAuthIdentity = AgentIdentityKey
                    };
                    DataSet_InTouchAgentIdentity.Add(data);
                }


                List<GetVIPRollTranInTouchResult> InTouch = new List<GetVIPRollTranInTouchResult>();
                InTouch.Add(DataSet_RollTranInTouch);

                SetVIPRollTranInTouchRt _rt = new SetVIPRollTranInTouchRt() {
                    RollTranInTouchData = InTouch.ToArray(),
                    StaffData = DataSet_Staff.ToArray(),
                    AgentIdentityData = DataSet_InTouchAgentIdentity.ToArray(),

                    InsertUpdate_Mode = 'U'
                };

                SetVIPRollTranInTouchRp _rp = __repository.SetVIPRollTranInTouch(_rt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void Del_Data() {

        }

        private long? LongToNull(long val) {
            if (val == 0)
                return null;
            else
                return val;
        }

        private void AddUsrCommandAction() {
            GetUsrResult selectedUsrRowID = UcStaffVMSearch.UsrData;
            if (selectedUsrRowID != null) {
                if (DataSet_UserLst.Where(a => a.RowID == selectedUsrRowID.RowID).Count() == 0)
                    DataSet_UserLst.Add(selectedUsrRowID);
            }
        }

        private void RemoveUserCommandAction(GetUsrResult pRecord) {
            try {
                DataSet_UserLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private async void SetFormData() {

            //set agent identity list
            foreach (GetVIPInTouchAgentIdentityResult agent in DataSet_InTouchAgentIdentity) {
                string AuthIdentityDisplay = Share.Global.OptionLst.InTouchIdentityOptList.Options.Where(a => a.Key == agent.wAuthIdentity).Select(a => a.Title).FirstOrDefault();
                InTouchAgentIdentity.SelectItemStr += AuthIdentityDisplay +  "\n";
            }


            
            //set staff follow list
            foreach(GetVIPServiceStaffResult staff in DataSet_Staff) {
                GetUsr_ByRowIDRt _rt = new GetUsr_ByRowIDRt() {
                    pRowID = staff.wUsrRID
                };

                GetUsr_ByRowIDRp _rp =  await __repository.GetUsr_ByRowIDAsync(_rt);
                GetUsr_ByRowIDResult return_usr_data = _rp.wLst.FirstOrDefault();
                GetUsrResult usrData = new GetUsrResult() {
                    RowID = return_usr_data.RowID,
                    wCName = return_usr_data.wCName,
                    wName = return_usr_data.wName
                };
              
                DataSet_UserLst.Add(usrData);
            }

          
        }
     



        #endregion
    }
}
