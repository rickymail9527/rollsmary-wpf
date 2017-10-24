using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;

namespace RollsMary.Place.ViewModel.PopUp {
    public class PopUpCustomerTravelMeetUpViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpCustomerTravelMeetUpViewModel>(TypeKey);
        }



        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POP_CUSTOMERTRAVEL;
            //ModuleTitle = Lang.typePLACE_NOTIFYAPPROVAL_Core;
            //TitleName = Lang.typePLACE_NOTIFYAPPROVAL_Core;
            base.Set_ViewModel();
        }

        private UcDateViewModel __UcDateVM_Start;
        public UcDateViewModel UcDateVM_Start {
            get {
                if (__UcDateVM_Start == null) {
                    __UcDateVM_Start = new UcDateViewModel();
                    __UcDateVM_Start.IsShowDate = true;
                    __UcDateVM_Start.IsShowYear = false;
                    __UcDateVM_Start.IsShowYearMth = false;
                    __UcDateVM_Start.IsShowTime = false;
                    __UcDateVM_Start.IsShowDateText = false;
                    __UcDateVM_Start.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_Start;
            }
        }

        private UcDateViewModel __UcDateVM_End;
        public UcDateViewModel UcDateVM_End {
            get {
                if (__UcDateVM_End == null) {
                    __UcDateVM_End = new UcDateViewModel();
                    __UcDateVM_End.IsShowDate = true;
                    __UcDateVM_End.IsShowYear = false;
                    __UcDateVM_End.IsShowYearMth = false;
                    __UcDateVM_End.IsShowTime = false;
                    __UcDateVM_End.IsShowDateText = false;
                    __UcDateVM_End.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_End;
            }
        }

        private UcListV2ViewModel __ServiceChoiceCB;
        public UcListV2ViewModel ServiceChoiceCB {
            get {
                if (__ServiceChoiceCB == null) {


                    __ServiceChoiceCB = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.ServiceChoiceOptLst.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txtMeepUpChoice,

                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }

                return __ServiceChoiceCB;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        private UcListV2ViewModel __MeetUpReasonCB;
        public UcListV2ViewModel MeetUpReasonCB {
            get {
                if (__MeetUpReasonCB == null) {


                    __MeetUpReasonCB = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.MeetUpReasonOptLst.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txtVisitReasonChoice,

                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }

                return __MeetUpReasonCB;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        private UcListViewModel __AgentIdentityListVM;
        public UcListViewModel AgentIdentityListVM {
            get {
                if (__AgentIdentityListVM == null) {


                    __AgentIdentityListVM = new UcListViewModel() {
                        ItemList = Share.Global.OptionLst.PlaceIdentityOptLst.Options,
                        ShowType = UcListShowType.ComboBox,
                        IsShowText = false

                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }

                return __AgentIdentityListVM;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        private UcListViewModel __ReferralFollowListVM;
        public UcListViewModel ReferralFollowListVM {
            get {
                if (__ReferralFollowListVM == null) {


                    __ReferralFollowListVM = new UcListViewModel() {
                        ItemList = Share.Global.OptionLst.ReferralFollowOptLst.Options,
                        ShowType = UcListShowType.ComboBox,
                        IsShowText = false

                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }

                return __ReferralFollowListVM;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }







    }
}
