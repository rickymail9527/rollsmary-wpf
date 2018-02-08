using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Core.Model;
using RollsMary.Share.Global;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Core.ViewModel.UserControls {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class NavigateHistoryViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<NavigateHistoryViewModel>(TypeKey);
        }

        #region private properties


        private ObservableCollection<NavigateHistory> __navigateHistoryList = new ObservableCollection<NavigateHistory>();
        private NavigateHistory __currentNavigateHistory = null;

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the NavigateHistoryViewModel class.
        /// </summary>
        public NavigateHistoryViewModel() {
            NavigateHistoryCommand = new RelayCommand<object>(OnNavigateHistoryCommand);
            //if (ViewModelBase.IsInDesignModeStatic) {
            //    SimpleIoc.Default.Register<IAuthService, DesignAuthService>();
            //}
        }

        #region commands

        public RelayCommand<object> NavigateHistoryCommand { get; private set; }

        #endregion commands

        #region getters and setters

        public ObservableCollection<NavigateHistory> NavigateHistoryList {
            get { return __navigateHistoryList; }
            //set {
            //    Set(() => NavigateHistoryList, ref __navigateHistoryList, value);
            //}
        }

        public NavigateHistory CurrentNavigateHistory {
            get {
                return __currentNavigateHistory;
            }
        }

        #endregion getters and setters

        #region public functions
        public void ClearHistory() {
            if (__navigateHistoryList != null)
                __navigateHistoryList.Clear();
        }

        public void AddHistory(NavigateHistory pHistory) {
            if (pHistory == null || pHistory.View == null || string.IsNullOrEmpty(pHistory.TitleName))
                return;

            NavigateHistory _nh = __navigateHistoryList.Where(w => w.View.GetType() == pHistory.View.GetType()).FirstOrDefault();

            if (_nh != null) {
                __currentNavigateHistory = _nh as NavigateHistory;
                __currentNavigateHistory.LastActiveTime = DateTime.Now;

                __navigateHistoryList = new ObservableCollection<NavigateHistory>(__navigateHistoryList.OrderByDescending(ob => ob.LastActiveTime));
                RaisePropertyChanged("NavigateHistoryList");

                return;
            }


            __navigateHistoryList.Insert(0, pHistory);
            pHistory.ItemKey = Share.Global.Func.Get_IncrementTypeKey(typeof(NavigateHistory));

            if (__navigateHistoryList.Count > SysInfo.MAX_NUM_OF_HISTORY) {
                int _removeIndex = __navigateHistoryList.Count - 1;
                if (__navigateHistoryList[_removeIndex] != null
                    && __navigateHistoryList[_removeIndex].View != null
                    && (ViewModelBase)(__navigateHistoryList[_removeIndex].View).DataContext != null
                    ) {
                    ((ViewModelBase)(__navigateHistoryList[_removeIndex].View).DataContext).Cleanup();
                }
                __navigateHistoryList.RemoveAt(_removeIndex);
            }
        }

        public void RemoveHistory(string pItemKey) {
            if (__navigateHistoryList.Where(w => w.ItemKey == pItemKey).Any())
                __navigateHistoryList.Remove(__navigateHistoryList.Where(w => w.ItemKey == pItemKey).FirstOrDefault());
        }

        public void RemoveCurrentHistory(NavigateHistory pHistory) {
            if (pHistory == null || pHistory.View == null)
                return;

            if (!__navigateHistoryList.Contains(pHistory)) {
                return;
            }
            __navigateHistoryList.Remove(pHistory);
        }

        #endregion public functions

        #region private functions

        private void OnNavigateHistoryCommand(object pHistory) {
            if (pHistory is NavigateHistory) {
                __currentNavigateHistory = pHistory as NavigateHistory;
                __currentNavigateHistory.LastActiveTime = DateTime.Now;

                __navigateHistoryList = new ObservableCollection<NavigateHistory>(__navigateHistoryList.OrderByDescending(ob => ob.LastActiveTime));
                RaisePropertyChanged("NavigateHistoryList");

                Messenger.Default.Send(new SelectNavigateHistoryMessage() {
                    ViewName = __currentNavigateHistory != null ? __currentNavigateHistory.GetType().Name : ""
                });
            }
        }

        #endregion private functions
    }
}