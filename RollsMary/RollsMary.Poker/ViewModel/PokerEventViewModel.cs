using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Windows;

namespace RollsMary.Poker.ViewModel {
    public sealed class PokerEventViewModel : MvvmObserver {

        private IPokerRepository __repository;
        DateTime? _startDate = null;
        DateTime? _endDate = null;

        private PokerEventCalendarViewModel __calendarVM;
        public PokerEventCalendarViewModel CalendarVM {
            get {
                return __calendarVM ?? (__calendarVM = new PokerEventCalendarViewModel());
            }
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {

                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    // 公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,

                        pCompIsShowLocation = true,
                        pCompIsShowCurrCode = false
                    });

                    //貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerCurrCodeOptLst.Options_All,
                        pUcList_ItemListName = Lang.txtCurrency
                    });

                    //賭局狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerGameStageOptLst.Options_all,

                        pUcList_ItemListName = Lang.wPokerGameStage
                    });
                    _spvm.UcList3VM.SelectedValue = "OPEN";

                    if (_spvm != null) {
                        //_spvm.UcCompanyVM.PropertyChanged += UcCompany_PropertyChanged;
                    }
                }

                return _spvm;

            }
        }

        public override bool Before_SearchCommand() {


            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {

            this.CalendarVM.SetCalendarFilter(_spvm.UcCompanyVM.SelectedCompany.wCompNo, _spvm.UcList2VM.SelectedValue, _spvm.UcList3VM.SelectedValue);
            this.CalendarVM.LoadData();
            base.Run_SearchCommand();
        }

        public override void Preload() {

            // LoadData(true);
            this.CalendarVM.SetCalendarFilter(_spvm.UcCompanyVM.SelectedCompany.wCompNo, _spvm.UcList2VM.SelectedValue, _spvm.UcList3VM.SelectedValue);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        public PokerEventViewModel() {
            this.__repository = new PokerRepository();
            CalendarVM.PropertyChanged += CalendarVM_PropertyChanged;

            this.Set_CommandEnable(CommandLst.CloseCommand, false);
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKEREVENT;
            SetDtlTitleName(Lang.typePOKEREVENT_Core);
            ModuleTitle = Lang.typePOKEREVENT_Core;
            this.TitleName = Lang.typePOKEREVENT_Core;
            base.Set_ViewModel();
        }


        private void CalendarVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(CalendarVM.SelectedDate):

                    //   BirthdayLstVM.SetBirthday(CalendarVM.SelectedDate);
                    break;
                default:
                    break;
            }
        }



        //public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
        //    this.CalendarVM.LoadData();
        //    this.BirthdayLstVM.LoadData();
        //}

        public void OnLoaded(object sender, RoutedEventArgs e) {
        }



    }
}
