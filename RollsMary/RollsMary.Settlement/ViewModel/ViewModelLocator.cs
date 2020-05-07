/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Settlement.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.Settlement.ViewModel {
    /// <summary>
    /// This class contains static references to all the view models in the
    /// application and provides an entry point for the bindings.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                SimpleIoc.Default.Register<Service.ISettlementRepository, Service.SettlementRepository>();
                SimpleIoc.Default.Register<DrinkBFLstViewModel>();
                SimpleIoc.Default.Register<DrinkBFDtlViewModel>();
                SimpleIoc.Default.Register<IOUPenaltyAdjDtlViewModel>();
                SimpleIoc.Default.Register<IOUPenaltyAdjLstViewModel>();
                SimpleIoc.Default.Register<IOUPenaltySetDtlViewModel>();
                SimpleIoc.Default.Register<IOUPenaltySetLstViewModel>();
                SimpleIoc.Default.Register<IOUPenaltySetUpdViewModel>();
                SimpleIoc.Default.Register<MonthEndAdjustViewModel>();
                SimpleIoc.Default.Register<RollingMonthlyAdjustLstViewModel>();
                SimpleIoc.Default.Register<SalarySettlementLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantSetLstViewModel>();
                SimpleIoc.Default.Register<SettleItemSetDrinkLstViewModel>();
                SimpleIoc.Default.Register<SettleItemSetLstViewModel>();
                SimpleIoc.Default.Register<SettleItemSetLstV2ViewModel>();
                SimpleIoc.Default.Register<SettleItemSetDtlViewModel>();
                SimpleIoc.Default.Register<SettleItemSetOtherDtlViewModel>();
                SimpleIoc.Default.Register<SettleItemSetOtherLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantViewModel>();
                SimpleIoc.Default.Register<SettleInstantV2ViewModel>();
                SimpleIoc.Default.Register<SettleTranInstantLstViewModel>();
                SimpleIoc.Default.Register<SettleTranLstViewModel>();
                SimpleIoc.Default.Register<SettleLocationPeriodDtlViewModel>();
                SimpleIoc.Default.Register<SettleRemarkDtlViewModel>();
                SimpleIoc.Default.Register<InterestRateLstViewModel>();
                SimpleIoc.Default.Register<BonusPointsLstViewModel>();
                SimpleIoc.Default.Register<BonusPointsDtlViewModel>();
                SimpleIoc.Default.Register<BonusPointsWorkLstViewModel>();
                SimpleIoc.Default.Register<BonusPointsLogDtlViewModel>();
                SimpleIoc.Default.Register<ShowErrorMsgLstViewModel>();
                SimpleIoc.Default.Register<BonusPointsApproveViewModel>();
                SimpleIoc.Default.Register<SettleTranComplexLstViewModel>();
                SimpleIoc.Default.Register<SettleRemarkComplexDtlViewModel>();
                SimpleIoc.Default.Register<SettleTranComplexPreviewViewModel>();
                SimpleIoc.Default.Register<SettleTranAdminModeViewModel>();
                SimpleIoc.Default.Register<SettleItemDrinkSetDtlViewModel>();
                SimpleIoc.Default.Register<SettleItemDrinkSetLstViewModel>();
                SimpleIoc.Default.Register<BFTranTransferLstViewModel>();
                SimpleIoc.Default.Register<BFTranTransferDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSettleListViewModel>();
                SimpleIoc.Default.Register<GroupMarkerSettleLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantCardSetLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopCustomerLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAddSettleInstantCommViewModel>();
                SimpleIoc.Default.Register<SettleInstantV3ViewModel>();
                SimpleIoc.Default.Register<SettleOutlineItemSetLstViewModel>();
                SimpleIoc.Default.Register<SettleTranComplexLst_DICJViewModel>();
                SimpleIoc.Default.Register<AWPointSpecialSetLstViewModel>();
                SimpleIoc.Default.Register<AWPointSpecialSetDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<Service.ISettlementRepository, Service.SettlementRepository>();

                SimpleIoc.Default.Register<DrinkBFLstViewModel>();
                SimpleIoc.Default.Register<DrinkBFDtlViewModel>();
                SimpleIoc.Default.Register<IOUPenaltyAdjDtlViewModel>();
                SimpleIoc.Default.Register<IOUPenaltyAdjLstViewModel>();
                SimpleIoc.Default.Register<IOUPenaltySetDtlViewModel>();
                SimpleIoc.Default.Register<IOUPenaltySetLstViewModel>();
                SimpleIoc.Default.Register<IOUPenaltySetUpdViewModel>();
                SimpleIoc.Default.Register<MonthEndAdjustViewModel>();
                SimpleIoc.Default.Register<RollingMonthlyAdjustLstViewModel>();
                SimpleIoc.Default.Register<SalarySettlementLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantSetLstViewModel>();
                SimpleIoc.Default.Register<SettleItemSetDrinkLstViewModel>();
                SimpleIoc.Default.Register<SettleItemSetDrinkLstViewModel>();
                SimpleIoc.Default.Register<SettleItemSetLstViewModel>();
                SimpleIoc.Default.Register<SettleItemSetLstV2ViewModel>();
                SimpleIoc.Default.Register<SettleItemSetDtlViewModel>();
                SimpleIoc.Default.Register<SettleItemSetOtherDtlViewModel>();
                SimpleIoc.Default.Register<SettleItemSetOtherLstViewModel>();
                SimpleIoc.Default.Register<SettleTranInstantLstViewModel>();
                SimpleIoc.Default.Register<SettleTranLstViewModel>();
                SimpleIoc.Default.Register<SettleLocationPeriodDtlViewModel>();
                SimpleIoc.Default.Register<SettleRemarkDtlViewModel>();
                SimpleIoc.Default.Register<InterestRateLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantViewModel>();
                SimpleIoc.Default.Register<SettleInstantV2ViewModel>();
                SimpleIoc.Default.Register<BonusPointsLstViewModel>();
                SimpleIoc.Default.Register<BonusPointsDtlViewModel>();
                SimpleIoc.Default.Register<BonusPointsWorkLstViewModel>();
                SimpleIoc.Default.Register<BonusPointsLogDtlViewModel>();
                SimpleIoc.Default.Register<ShowErrorMsgLstViewModel>();
                SimpleIoc.Default.Register<BonusPointsApproveViewModel>();
                SimpleIoc.Default.Register<SettleTranComplexLstViewModel>();
                SimpleIoc.Default.Register<SettleRemarkComplexDtlViewModel>();
                SimpleIoc.Default.Register<SettleTranComplexPreviewViewModel>();
                SimpleIoc.Default.Register<SettleTranAdminModeViewModel>();
                SimpleIoc.Default.Register<SettleItemDrinkSetDtlViewModel>();
                SimpleIoc.Default.Register<SettleItemDrinkSetLstViewModel>();
                SimpleIoc.Default.Register<BFTranTransferLstViewModel>();
                SimpleIoc.Default.Register<BFTranTransferDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSettleListViewModel>();
                SimpleIoc.Default.Register<GroupMarkerSettleLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantCardSetLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopCustomerLstViewModel>();
                SimpleIoc.Default.Register<SettleInstantLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAddSettleInstantCommViewModel>();
                SimpleIoc.Default.Register<SettleInstantV3ViewModel>();
                SimpleIoc.Default.Register<SettleOutlineItemSetLstViewModel>();
                SimpleIoc.Default.Register<SettleTranComplexLst_DICJViewModel>();
                SimpleIoc.Default.Register<AWPointSpecialSetLstViewModel>();
                SimpleIoc.Default.Register<AWPointSpecialSetDtlViewModel>();
            }

        }

        public static DrinkBFLstViewModel DrinkBFLst(string pKey) {
            string _key = Func.Get_RealKey<DrinkBFLstViewModel>(pKey);
            DrinkBFLstViewModel _vm = ServiceLocator.Current.GetInstance<DrinkBFLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static DrinkBFDtlViewModel DrinkBFDtl(string pKey) {
            string _key = Func.Get_RealKey<DrinkBFDtlViewModel>(pKey);
            DrinkBFDtlViewModel _vm = ServiceLocator.Current.GetInstance<DrinkBFDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static GroupMarkerSettleLstViewModel GroupMarkerSettleLst(string pKey) {
            string _key = Func.Get_RealKey<GroupMarkerSettleLstViewModel>(pKey);
            GroupMarkerSettleLstViewModel _vm = ServiceLocator.Current.GetInstance<GroupMarkerSettleLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static IOUPenaltyAdjDtlViewModel IOUPenaltyAdjDtl(string pKey) {
            string _key = Func.Get_RealKey<IOUPenaltyAdjDtlViewModel>(pKey);
            IOUPenaltyAdjDtlViewModel _vm = ServiceLocator.Current.GetInstance<IOUPenaltyAdjDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static IOUPenaltyAdjLstViewModel IOUPenaltyAdjLst(string pKey) {
            string _key = Func.Get_RealKey<IOUPenaltyAdjLstViewModel>(pKey);
            IOUPenaltyAdjLstViewModel _vm = ServiceLocator.Current.GetInstance<IOUPenaltyAdjLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static IOUPenaltySetDtlViewModel IOUPenaltySetDtl(string pKey) {
            string _key = Func.Get_RealKey<IOUPenaltySetDtlViewModel>(pKey);
            IOUPenaltySetDtlViewModel _vm = ServiceLocator.Current.GetInstance<IOUPenaltySetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static IOUPenaltySetLstViewModel IOUPenaltySetLst(string pKey) {
            string _key = Func.Get_RealKey<IOUPenaltySetLstViewModel>(pKey);
            IOUPenaltySetLstViewModel _vm = ServiceLocator.Current.GetInstance<IOUPenaltySetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static IOUPenaltySetUpdViewModel IOUPenaltySetUpd(string pKey) {
            string _key = Func.Get_RealKey<IOUPenaltySetUpdViewModel>(pKey);
            IOUPenaltySetUpdViewModel _vm = ServiceLocator.Current.GetInstance<IOUPenaltySetUpdViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MonthEndAdjustViewModel MonthEndAdjust(string pKey) {
            string _key = Func.Get_RealKey<MonthEndAdjustViewModel>(pKey);
            MonthEndAdjustViewModel _vm = ServiceLocator.Current.GetInstance<MonthEndAdjustViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RollingMonthlyAdjustLstViewModel RollingMonthlyAdjustLst(string pKey) {
            string _key = Func.Get_RealKey<RollingMonthlyAdjustLstViewModel>(pKey);
            RollingMonthlyAdjustLstViewModel _vm = ServiceLocator.Current.GetInstance<RollingMonthlyAdjustLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SalarySettlementLstViewModel SalarySettlementLst(string pKey) {
            string _key = Func.Get_RealKey<SalarySettlementLstViewModel>(pKey);
            SalarySettlementLstViewModel _vm = ServiceLocator.Current.GetInstance<SalarySettlementLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SettleInstantSetLstViewModel SettleInstantSetLst(string pKey) {
            string _key = Func.Get_RealKey<SettleInstantSetLstViewModel>(pKey);
            SettleInstantSetLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleInstantSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleItemSetDrinkLstViewModel SettleItemSetDrinkLst(string pKey) {
            string _key = Func.Get_RealKey<SettleItemSetDrinkLstViewModel>(pKey);
            SettleItemSetDrinkLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemSetDrinkLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleInstantViewModel SettleInstant(string pKey) {
            string _key = Func.Get_RealKey<SettleInstantViewModel>(pKey);
            SettleInstantViewModel _vm = ServiceLocator.Current.GetInstance<SettleInstantViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleInstantV2ViewModel SettleInstantV2(string pKey) {
            string _key = Func.Get_RealKey<SettleInstantV2ViewModel>(pKey);
            SettleInstantV2ViewModel _vm = ServiceLocator.Current.GetInstance<SettleInstantV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleItemSetLstViewModel SettleItemSetLst(string pKey) {
            string _key = Func.Get_RealKey<SettleItemSetLstViewModel>(pKey);
            SettleItemSetLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static SettleItemSetLstV2ViewModel SettleItemSetLstV2(string pKey) {
            string _key = Func.Get_RealKey<SettleItemSetLstV2ViewModel>(pKey);
            SettleItemSetLstV2ViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemSetLstV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleItemSetDtlViewModel SettleItemSetDtl(string pKey) {
            string _key = Func.Get_RealKey<SettleItemSetDtlViewModel>(pKey);
            SettleItemSetDtlViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemSetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleItemSetOtherDtlViewModel SettleItemSetOtherDtl(string pKey) {
            string _key = Func.Get_RealKey<SettleItemSetOtherDtlViewModel>(pKey);
            SettleItemSetOtherDtlViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemSetOtherDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SettleItemSetOtherLstViewModel SettleItemSetOtherLst(string pKey) {
            string _key = Func.Get_RealKey<SettleItemSetOtherLstViewModel>(pKey);
            SettleItemSetOtherLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemSetOtherLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SettleTranInstantLstViewModel SettleTranInstantLst(string pKey) {
            string _key = Func.Get_RealKey<SettleTranInstantLstViewModel>(pKey);
            SettleTranInstantLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleTranInstantLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SettleTranLstViewModel SettleTranLst(string pKey) {
            string _key = Func.Get_RealKey<SettleTranLstViewModel>(pKey);
            SettleTranLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleLocationPeriodDtlViewModel SettleLocationPeriodDtl(string pKey) {
            string _key = Func.Get_RealKey<SettleLocationPeriodDtlViewModel>(pKey);
            SettleLocationPeriodDtlViewModel _vm = ServiceLocator.Current.GetInstance<SettleLocationPeriodDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleRemarkDtlViewModel SettleRemarkDtl(string pKey) {
            string _key = Func.Get_RealKey<SettleRemarkDtlViewModel>(pKey);
            SettleRemarkDtlViewModel _vm = ServiceLocator.Current.GetInstance<SettleRemarkDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static InterestRateLstViewModel InterestRateLst(string pKey) {
            string _key = Func.Get_RealKey<InterestRateLstViewModel>(pKey);
            InterestRateLstViewModel _vm = ServiceLocator.Current.GetInstance<InterestRateLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BonusPointsLstViewModel BonusPointsLst(string pKey) {
            string _key = Func.Get_RealKey<BonusPointsLstViewModel>(pKey);
            BonusPointsLstViewModel _vm = ServiceLocator.Current.GetInstance<BonusPointsLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BonusPointsDtlViewModel BonusPointsDtl(string pKey) {
            string _key = Func.Get_RealKey<BonusPointsDtlViewModel>(pKey);
            BonusPointsDtlViewModel _vm = ServiceLocator.Current.GetInstance<BonusPointsDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BonusPointsWorkLstViewModel BonusPointsWorkLst(string pKey) {
            string _key = Func.Get_RealKey<BonusPointsWorkLstViewModel>(pKey);
            BonusPointsWorkLstViewModel _vm = ServiceLocator.Current.GetInstance<BonusPointsWorkLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BonusPointsLogDtlViewModel BonusPointsLogDtl(string pKey) {
            string _key = Func.Get_RealKey<BonusPointsLogDtlViewModel>(pKey);
            BonusPointsLogDtlViewModel _vm = ServiceLocator.Current.GetInstance<BonusPointsLogDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ShowErrorMsgLstViewModel ShowErrorMsgLst(string pKey) {
            string _key = Func.Get_RealKey<ShowErrorMsgLstViewModel>(pKey);
            ShowErrorMsgLstViewModel _vm = ServiceLocator.Current.GetInstance<ShowErrorMsgLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BonusPointsApproveViewModel BonusPointsApprove(string pKey) {
            string _key = Func.Get_RealKey<BonusPointsApproveViewModel>(pKey);
            BonusPointsApproveViewModel _vm = ServiceLocator.Current.GetInstance<BonusPointsApproveViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleTranComplexLstViewModel SettleTranComplexLst(string pKey) {
            string _key = Func.Get_RealKey<SettleTranComplexLstViewModel>(pKey);
            SettleTranComplexLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleTranComplexLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleRemarkComplexDtlViewModel SettleRemarkComplexDtl(string pKey) {
            string _key = Func.Get_RealKey<SettleRemarkComplexDtlViewModel>(pKey);
            SettleRemarkComplexDtlViewModel _vm = ServiceLocator.Current.GetInstance<SettleRemarkComplexDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleTranComplexPreviewViewModel SettleTranComplexPreview(string pKey) {
            string _key = Func.Get_RealKey<SettleTranComplexPreviewViewModel>(pKey);
            SettleTranComplexPreviewViewModel _vm = ServiceLocator.Current.GetInstance<SettleTranComplexPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleTranAdminModeViewModel SettleTranAdminMode(string pKey) {
            string _key = Func.Get_RealKey<SettleTranAdminModeViewModel>(pKey);
            SettleTranAdminModeViewModel _vm = ServiceLocator.Current.GetInstance<SettleTranAdminModeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleItemDrinkSetDtlViewModel SettleItemDrinkSetDtl(string pKey) {
            string _key = Func.Get_RealKey<SettleItemDrinkSetDtlViewModel>(pKey);
            SettleItemDrinkSetDtlViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemDrinkSetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleItemDrinkSetLstViewModel SettleItemDrinkSetLst(string pKey) {
            string _key = Func.Get_RealKey<SettleItemDrinkSetLstViewModel>(pKey);
            SettleItemDrinkSetLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleItemDrinkSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BFTranTransferLstViewModel BFTranTransferLst(string pKey) {
            string _key = Func.Get_RealKey<BFTranTransferLstViewModel>(pKey);
            BFTranTransferLstViewModel _vm = ServiceLocator.Current.GetInstance<BFTranTransferLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BFTranTransferDtlViewModel BFTranTransferDtl(string pKey) {
            string _key = Func.Get_RealKey<BFTranTransferDtlViewModel>(pKey);
            BFTranTransferDtlViewModel _vm = ServiceLocator.Current.GetInstance<BFTranTransferDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupSettleListViewModel PopupSettleList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSettleListViewModel>(pKey);
            Popup.PopupSettleListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSettleListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupAddSettleInstantCommViewModel PopupAddSettleInstantComm(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAddSettleInstantCommViewModel>(pKey);
            Popup.PopupAddSettleInstantCommViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAddSettleInstantCommViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleInstantCardSetLstViewModel SettleInstantCardSetLst(string pKey) {
            string _key = Func.Get_RealKey<SettleInstantCardSetLstViewModel>(pKey);
            SettleInstantCardSetLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleInstantCardSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopCustomerLstViewModel PopCustomerLst(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopCustomerLstViewModel>(pKey);
            Popup.PopCustomerLstViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopCustomerLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleInstantLstViewModel SettleInstantLst(string pKey) {
            string _key = Func.Get_RealKey<SettleInstantLstViewModel>(pKey);
            SettleInstantLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleInstantLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleInstantV3ViewModel SettleInstantV3(string pKey) {
            string _key = Func.Get_RealKey<SettleInstantV3ViewModel>(pKey);
            SettleInstantV3ViewModel _vm = ServiceLocator.Current.GetInstance<SettleInstantV3ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleOutlineItemSetLstViewModel SettleOutlineItemSetLst(string pKey) {
            string _key = Func.Get_RealKey<SettleOutlineItemSetLstViewModel>(pKey);
            SettleOutlineItemSetLstViewModel _vm = ServiceLocator.Current.GetInstance<SettleOutlineItemSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleTranComplexLst_DICJViewModel SettleTranComplexLst_DICJ(string pKey) {
            string _key = Func.Get_RealKey<SettleTranComplexLst_DICJViewModel>(pKey);
            SettleTranComplexLst_DICJViewModel _vm = ServiceLocator.Current.GetInstance<SettleTranComplexLst_DICJViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AWPointSpecialSetLstViewModel AWPointSpecialSetLst(string pKey)
        {
            string _key = Func.Get_RealKey<AWPointSpecialSetLstViewModel>(pKey);
            AWPointSpecialSetLstViewModel _vm = ServiceLocator.Current.GetInstance<AWPointSpecialSetLstViewModel>(_key);
            return _vm;
        }

        public static AWPointSpecialSetDtlViewModel AWPointSpecialSetDtl(string pKey)
        {
            string _key = Func.Get_RealKey<AWPointSpecialSetDtlViewModel>(pKey);
            AWPointSpecialSetDtlViewModel _vm = ServiceLocator.Current.GetInstance<AWPointSpecialSetDtlViewModel>(_key);
            return _vm;
        }


        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.ISettlementRepository>();
            SimpleIoc.Default.Unregister<BFTranTransferLstViewModel>();
            SimpleIoc.Default.Unregister<BFTranTransferDtlViewModel>();
            SimpleIoc.Default.Unregister<DrinkBFLstViewModel>();
            SimpleIoc.Default.Unregister<DrinkBFDtlViewModel>();
            SimpleIoc.Default.Unregister<IOUPenaltyAdjDtlViewModel>();
            SimpleIoc.Default.Unregister<IOUPenaltyAdjLstViewModel>();
            SimpleIoc.Default.Unregister<IOUPenaltySetDtlViewModel>();
            SimpleIoc.Default.Unregister<IOUPenaltySetLstViewModel>();
            SimpleIoc.Default.Unregister<IOUPenaltySetUpdViewModel>();
            SimpleIoc.Default.Unregister<MonthEndAdjustViewModel>();
            SimpleIoc.Default.Unregister<RollingMonthlyAdjustLstViewModel>();
            SimpleIoc.Default.Unregister<SalarySettlementLstViewModel>();
            SimpleIoc.Default.Unregister<SettleInstantSetLstViewModel>();
            SimpleIoc.Default.Unregister<SettleItemSetDrinkLstViewModel>();
            SimpleIoc.Default.Unregister<SettleItemSetLstViewModel>();
            SimpleIoc.Default.Unregister<SettleItemSetDtlViewModel>();
            SimpleIoc.Default.Unregister<SettleItemSetLstV2ViewModel>();
            SimpleIoc.Default.Unregister<SettleItemSetOtherDtlViewModel>();
            SimpleIoc.Default.Unregister<SettleItemSetOtherLstViewModel>();
            SimpleIoc.Default.Unregister<SettleTranInstantLstViewModel>();
            SimpleIoc.Default.Unregister<SettleTranLstViewModel>();
            SimpleIoc.Default.Unregister<SettleLocationPeriodDtlViewModel>();
            SimpleIoc.Default.Unregister<SettleRemarkDtlViewModel>();
            SimpleIoc.Default.Unregister<InterestRateLstViewModel>();
            SimpleIoc.Default.Unregister<SettleInstantViewModel>();
            SimpleIoc.Default.Unregister<BonusPointsLstViewModel>();
            SimpleIoc.Default.Unregister<BonusPointsDtlViewModel>();
            SimpleIoc.Default.Unregister<BonusPointsWorkLstViewModel>();
            SimpleIoc.Default.Unregister<BonusPointsLogDtlViewModel>();
            SimpleIoc.Default.Unregister<ShowErrorMsgLstViewModel>();
            SimpleIoc.Default.Unregister<BonusPointsApproveViewModel>();
            SimpleIoc.Default.Unregister<SettleTranComplexLstViewModel>();
            SimpleIoc.Default.Unregister<SettleRemarkComplexDtlViewModel>();
            SimpleIoc.Default.Unregister<SettleTranComplexPreviewViewModel>();
            SimpleIoc.Default.Unregister<SettleTranAdminModeViewModel>();
            SimpleIoc.Default.Unregister<SettleItemDrinkSetDtlViewModel>();
            SimpleIoc.Default.Unregister<SettleItemDrinkSetLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSettleListViewModel>();
            SimpleIoc.Default.Unregister<GroupMarkerSettleLstViewModel>();
            SimpleIoc.Default.Unregister<SettleInstantCardSetLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopCustomerLstViewModel>();
            SimpleIoc.Default.Unregister<SettleInstantLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAddSettleInstantCommViewModel>();
            SimpleIoc.Default.Unregister<SettleInstantV3ViewModel>();
            SimpleIoc.Default.Unregister<SettleOutlineItemSetLstViewModel>();
            SimpleIoc.Default.Unregister<SettleTranComplexLst_DICJViewModel>();
            SimpleIoc.Default.Unregister<AWPointSpecialSetLstViewModel>();
            SimpleIoc.Default.Unregister<AWPointSpecialSetDtlViewModel>();
        }
    }
}