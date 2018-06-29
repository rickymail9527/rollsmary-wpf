using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.VIP.ViewModel {
    public class VIPServiceListViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VIPServiceListViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        public VIPServiceListViewModel(IVipRepository pRepository) {
            __repository = pRepository;
        }

        #region "private properties"
        private IVipRepository __repository;

        #endregion "private properties"




        //private RelayCommand<object> __SetSortingCommand;

        //public RelayCommand<object> SetSortingCommand {
        //    get {
        //        if (__SetSortingCommand == null) {
        //            __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
        //        }
        //        return __SetSortingCommand;
        //    }
        //}




        //private string _sort = "_Desc";
        //public string Sort { get { return _sort; } set { Set(() => Sort, ref _sort, value); } }

        private List<Option> _TeamFollowStaff = new List<Option>();
        public List<Option> TeamFollowStaff {
            get {
                return _TeamFollowStaff;
            }
            set { Set(() => TeamFollowStaff, ref _TeamFollowStaff, value); }
        }


        private string _wTouchStatus = "";
        public string wTouchStatus { get { return _wTouchStatus; } set { Set(() => wTouchStatus, ref _wTouchStatus, value); } }

        private UcDateTimePeriodViewModel _UcDateTimePeriodVM;
        public UcDateTimePeriodViewModel UcDateTimePeriodVM {
            get {
                if (_UcDateTimePeriodVM == null) {

                    _UcDateTimePeriodVM = new UcDateTimePeriodViewModel();
                    _UcDateTimePeriodVM.IsShowTime = false;
                    _UcDateTimePeriodVM.IsShowDateShift = false;
                    UcDateTimePeriodVM.wFmDate = UcDateTimePeriodVM.wToDate = null;
                    UcDateTimePeriodVM.txtDate = "";



                }

                return _UcDateTimePeriodVM;
            }
            set { Set(() => UcDateTimePeriodVM, ref _UcDateTimePeriodVM, value); }
        }


        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.VisAgentCodeText = Visibility.Collapsed;
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private UcDepartmentViewModel _UcTeamMemberVM;
        public UcDepartmentViewModel UcTeamMemberVM {
            get {
                //Load when using control
                if (_UcTeamMemberVM == null) {
                    _UcTeamMemberVM = new UcDepartmentViewModel();

                }
                return _UcTeamMemberVM;
            }
        }

        //private ICommand __AddTipsTranCommand;
        //public ICommand AddTipsTranCommand {
        //    get {
        //        if (__AddTipsTranCommand == null) {
        //            __AddTipsTranCommand = new RelayCommand<object>((param) => AddTipsTranCommandAction());
        //        }
        //        return __AddTipsTranCommand;
        //    }
        //}


        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VIPSERVICELST;
            ModuleTitle = Lang.typeVIPSERVICELST_Core;
            TitleName = Lang.typeVIPSERVICELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();
            InitControl();
            base.Preload();
        }


        //public override void Run_AddCommand() {
        //    AddTipsTranCommandAction();
        //    base.Run_AddCommand();
        //}


        //public override void Run_SearchCommand() {
        //    LoadData(true);
        //    base.Run_SearchCommand();
        //}

        //public override void Run_ResetCommand() {
        //    SearchPanelVM.Reset();
        //    LoadData();
        //    base.Run_ResetCommand();
        //}

        //public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
        //    LoadData();
        //}

        #endregion

        #region "private function"
        private void InitControl() {



            foreach (var item in UcTeamMemberVM.AllTeamMemberResult.Where(x => x.wDept == "HOUSEKEEPER").Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
                TeamFollowStaff.Add(new Option {
                    KeyID = item.wUsrRID ?? 0,
                    Title = item.wCName
                });
            }
            // 

            UcTeamMemberVM.SelectedDepartment = UcTeamMemberVM.DepartmentResult.Where(x => x.Key == "HOUSEKEEPER").FirstOrDefault();
            UcTeamMemberVM.IsShowTeamMember = true;
            UcTeamMemberVM.IsShowDepartment = false;
            UcTeamMemberVM.IsShowTeam = false;
            UcTeamMemberVM.IsShowAllDepartment = false;
            UcTeamMemberVM.IsShowDepartmentLabel = false;
            UcTeamMemberVM.IsShowTeamLabel = false;
            UcTeamMemberVM.IsShowTeamMemberLabel = false;
        }




        #endregion
    }
}
