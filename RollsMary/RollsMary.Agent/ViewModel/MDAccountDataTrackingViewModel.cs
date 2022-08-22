using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.CRMDashboard;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Base.ViewModel.UserControls.CRMDashboard;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Agent.ViewModel {
    public class MDAccountDataTrackingViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            if (_UCMDAgentListVM != null) {
                _UCMDAgentListVM.Cleanup();
            }
            if (_UCMDNewAssignListVM != null) {
                _UCMDNewAssignListVM.Cleanup();
            }

            if (_UCMDTransferListVM != null) {
                _UCMDTransferListVM.Cleanup();
            }
            if (_UcMDChartTopInfoVM != null) {
                _UcMDChartTopInfoVM.Cleanup();
            }
            if (_UcTeamMemberListVM != null) {
                _UcTeamMemberListVM.Cleanup();
            }
            if (_UCMDAgentTripListVM != null) {
                _UCMDAgentTripListVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDAccountDataTrackingViewModel>(TypeKey);
        }
        private AgentRepository __repository = new AgentRepository();



        #region "getter and setter"

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wVouYearMth,
                        pParentPanel = ParentPanel.NormalPanel,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UsrId,
                        pVisibility = true,
                        pSeq = 3,
                    });

                    // InitControl();
                }
                return _spvm;
            }
        }
        private UCMDAgentListViewModel _UCMDAgentListVM;
        public UCMDAgentListViewModel UCMDAgentListVM {
            get {
                if (_UCMDAgentListVM == null) {
                    _UCMDAgentListVM = new UCMDAgentListViewModel() {
                        VisSearchPanel = System.Windows.Visibility.Visible
                    };
                }
                return _UCMDAgentListVM;
            }
        }

        private UCMDNewAssignListViewModel _UCMDNewAssignListVM;
        public UCMDNewAssignListViewModel UCMDNewAssignListVM {
            get {
                if (_UCMDNewAssignListVM == null) {
                    _UCMDNewAssignListVM = new UCMDNewAssignListViewModel() {
                        VisSearchPanel = System.Windows.Visibility.Visible
                    };
                }
                return _UCMDNewAssignListVM;
            }
        }

        private UCMDTransferListViewModel _UCMDTransferListVM;
        public UCMDTransferListViewModel UCMDTransferListVM {
            get {
                if (_UCMDTransferListVM == null) {
                    _UCMDTransferListVM = new UCMDTransferListViewModel() {

                    };
                }
                return _UCMDTransferListVM;
            }
        }


        private UcMDChartTopInfoViewModel _UcMDChartTopInfoVM;
        public UcMDChartTopInfoViewModel UcMDChartTopInfoVM {
            get {
                if (_UcMDChartTopInfoVM == null) {
                    _UcMDChartTopInfoVM = new UcMDChartTopInfoViewModel() {
                    };
                }
                return _UcMDChartTopInfoVM;
            }

        }

        private UcTeamMemberListViewModel _UcTeamMemberListVM;
        public UcTeamMemberListViewModel UcTeamMemberListVM {
            get {
                if (_UcTeamMemberListVM == null) {
                    _UcTeamMemberListVM = new UcTeamMemberListViewModel() { };

                }
                return _UcTeamMemberListVM;
            }
        }

        private UCMDAgentTripListViewModel _UCMDAgentTripListVM;
        public UCMDAgentTripListViewModel UCMDAgentTripListVM {
            get {
                if (_UCMDAgentTripListVM == null) {
                    _UCMDAgentTripListVM = new UCMDAgentTripListViewModel() {
                        BaseParentTypeKey = this.TypeKey
                    };
                }
                return _UCMDAgentTripListVM;
            }
        }




        #endregion "getter and setter"

        #region "command"

        #endregion "command"

        #region "public function"

        public MDAccountDataTrackingViewModel(IAgentRepository pRepository) {

        }
        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.MD_ACCOUNTDATATRACKING;
            TitleName = Lang.typeMD_ACCOUNTDATATRACKING_Core;// ;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData != null && ParamIn.bData is ChartPieDisplayModelMessage) {
                ChartPieDisplayModelMessage _message = (ChartPieDisplayModelMessage)ParamIn.bData;
                if (_message != null) {
                    SearchPanelVM.UcDateVM.wYearMth = _message.pYearMth;
                    SearchPanelVM.UcStaffVM.wUsrRid = LoginInfo.wUserId;
                    SearchPanelVM.UcStaffVM.GetStaffInfo();
                    SearchPanelVM.UcStaffVM.wIsEnabled = false;
                    UCMDAgentListVM.SearchPanelVM.AddControl("wGroupType", _message.model.wGroupTypeCode);
                    UCMDAgentListVM.SearchPanelVM.AddControl("wYearMth", _message.pYearMth);
                }
                Run_Base_Command(CommandLst.SearchCommand);
            }


            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }
        #endregion "public function"

        #region "private function"
        private async void LoadData() {
            UcMDChartTopInfoVM.UsrID = SearchPanelVM.UcStaffVM.wRowId;
            UcMDChartTopInfoVM.Role = (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "";
            UcMDChartTopInfoVM.pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "";
            UcMDChartTopInfoVM.PreLoad();


            UcTeamMemberListVM.GetMDTeamAnalysisRt = new Base.BaseService.GetMDTeamAnalysisRt {

                //pYearMth = "",
                //pUsrRid = 1000001580,
                //pLineGrp = ""

                pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                pUsrRid = SearchPanelVM.UcStaffVM.wRowId,
                pLineGrp = LoginInfo.wLineGrp
            };

            UCMDAgentListVM.UsrID = (SearchPanelVM.UcStaffVM.wRowId).ToString();
            UCMDNewAssignListVM.UsrID = (SearchPanelVM.UcStaffVM.wRowId).ToString();
            UCMDTransferListVM.UsrID = (SearchPanelVM.UcStaffVM.wRowId).ToString();
            UCMDAgentListVM.SearchLstCommand.Execute(null);
            UCMDNewAssignListVM.SearchLstCommand.Execute(null);
            UCMDTransferListVM.SearchLstCommand.Execute(null);
            UCMDAgentTripListVM.SearchLstCommand.Execute(null);
            SearchPanelVM.ShowShortSearchPanel();
        }





        #endregion "private function"c




    }
}
