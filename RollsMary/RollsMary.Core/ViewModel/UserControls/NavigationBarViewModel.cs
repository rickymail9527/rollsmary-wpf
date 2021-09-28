using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;

namespace RollsMary.Core.ViewModel.UserControls {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class NavigationBarViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<NavigationBarViewModel>(TypeKey);
        }

        #region private properties

        private ObservableCollection<NavigationItemModel> __navigationItemDataList = new ObservableCollection<NavigationItemModel>();
        private NavigationItemModel __currentNavigationPage = null;
        private int __lastItemIndex = 0;

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the NavigateHistoryViewModel class.
        /// </summary>
        public NavigationBarViewModel() {
            NavigatePageCommand = new RelayCommand<object>(OnNavigationCommand);
            //if (ViewModelBase.IsInDesignModeStatic) {
            //    SimpleIoc.Default.Register<IAuthService, DesignAuthService>();
            //}
        }

        #region commands

        public RelayCommand<object> NavigatePageCommand { get; private set; }

        #endregion commands

        #region getters and setters

        public ObservableCollection<NavigationItemModel> NavigationItemDataList {
            get { return __navigationItemDataList; }
            set {
                //if (__navigationItemDataList.Count > 0) {
                //    Test = __navigationItemDataList[__navigationItemDataList.Count - 1].Title;
                //}
                Set(() => NavigationItemDataList, ref __navigationItemDataList, value);
                LastItemIndex = value.Count - 1;
            }
        }

        public int LastItemIndex {
            get { return __lastItemIndex; }
            set { Set(() => LastItemIndex, ref __lastItemIndex, value); }
        }

        //private string __test = "";
        //public string Test {
        //    get { return __test; }
        //    set { Set(() => Test, ref __test, value); }
        //}

        public NavigationItemModel CurrentNavigationItemData {
            get {
                return __currentNavigationPage;
            }
        }

        #endregion getters and setters

        #region private functions

        private void OnNavigationCommand(object pNavigationItem) {
            if (pNavigationItem is NavigationItemModel) {
                NavigationItemModel _nim = pNavigationItem as NavigationItemModel;
                Messenger.Default.Send(new Base.Model.FunctionMessage {
                    pNamespace = _nim.TargetNamespace,
                    pLibraryName = _nim.TargetLibraryName,
                    pMenuFunctionCd = _nim.MenuFunctionCd,
                    pParam = new ModelBase() { bData = _nim.TargetRequestModel },
                    pPassBackKey = _nim.TargetViewModelTypeKey,
                    pActionType = ActionType.HISTORY,
                    //pViewModelInitObject = _nim.TargetRequestModel
                });
            }
        }

        #endregion private functions
    }
}