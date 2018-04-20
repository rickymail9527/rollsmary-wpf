using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Core.Model;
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
    public class AgentNavigateHistoryViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentNavigateHistoryViewModel>(TypeKey);
        }

        #region private properties

        private ObservableCollection<AgentNavigateHistory> __agentNavigateHistoryList = new ObservableCollection<AgentNavigateHistory>();
        private AgentNavigateHistory __currentAgentNavigateHistory = null;

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the AgentNavigateHistoryViewModel class.
        /// </summary>
        public AgentNavigateHistoryViewModel() {
            AgentNavigateHistoryCommand = new RelayCommand<object>(OnAgentNavigateHistoryCommand);
        }

        #region commands

        public RelayCommand<object> AgentNavigateHistoryCommand { get; private set; }

        #endregion commands

        #region getters and setters

        public ObservableCollection<AgentNavigateHistory> AgentNavigateHistoryList {
            get { return __agentNavigateHistoryList; }
            //set {
            //    Set(() => AgentNavigateHistoryList, ref __agentNavigateHistoryList, value);
            //}
        }

        public AgentNavigateHistory CurrentAgentNavigateHistory {
            get {
                return __currentAgentNavigateHistory;
            }
        }

        #endregion getters and setters

        #region public functions

        public void ClearHistory() {
            if (__agentNavigateHistoryList != null)
                __agentNavigateHistoryList.Clear();
        }

        public void AddHistory(AgentNavigateHistory pHistory) {
            if (pHistory == null)
                return;

            AgentNavigateHistory _oriAnh = __agentNavigateHistoryList.Where(w => w.pAgentCode == pHistory.pAgentCode
                                                     || w.AgentCodeDisplay == pHistory.pAgentCode
                                                     || w.AgentCodeOld == pHistory.pAgentCode
                                                     || w.AgentCodeSrc == pHistory.pAgentCode).FirstOrDefault();

            if (_oriAnh != null) {
                __currentAgentNavigateHistory = _oriAnh;
                __currentAgentNavigateHistory.LastActiveTime = DateTime.Now;

                __agentNavigateHistoryList = new ObservableCollection<AgentNavigateHistory>(__agentNavigateHistoryList.OrderByDescending(ob => ob.LastActiveTime));

                RaisePropertyChanged("AgentNavigateHistoryList");

                return;
            }

            __agentNavigateHistoryList.Insert(0, pHistory);
            pHistory.ItemKey = Share.Global.Func.Get_IncrementTypeKey(typeof(AgentNavigateHistory));

            if (__agentNavigateHistoryList.Count > Share.Global.SysInfo.MAX_NUM_OF_AGENT_HISTORY) {
                int _removeIndex = __agentNavigateHistoryList.Count - 1;
                if (__agentNavigateHistoryList[_removeIndex] != null) {
                    ((ViewModelBase)(__agentNavigateHistoryList[_removeIndex].View).DataContext).Cleanup();
                }

                __agentNavigateHistoryList.RemoveAt(_removeIndex);

            }
        }

        public void RemoveHistory(string pItemKey) {
            if (__agentNavigateHistoryList.Where(w => w.ItemKey == pItemKey).Any())
                __agentNavigateHistoryList.Remove(__agentNavigateHistoryList.Where(w => w.ItemKey == pItemKey).FirstOrDefault());


        }

        #endregion public functions

        #region private functions

        private void OnAgentNavigateHistoryCommand(object pHistory) {
            if (pHistory is AgentNavigateHistory) {
                __currentAgentNavigateHistory = pHistory as AgentNavigateHistory;
                __currentAgentNavigateHistory.LastUpdateTime = __currentAgentNavigateHistory.LastActiveTime;
                __currentAgentNavigateHistory.LastActiveTime = DateTime.Now;

                __agentNavigateHistoryList = new ObservableCollection<AgentNavigateHistory>(__agentNavigateHistoryList.OrderByDescending(ob => ob.LastActiveTime));

                RaisePropertyChanged("AgentNavigateHistoryList");

                Messenger.Default.Send(new SelectAgentNavigateHistoryMessage() {
                    ViewName = __currentAgentNavigateHistory != null ? __currentAgentNavigateHistory.GetType().Name : ""
                });
            }
        }

        #endregion private functions
    }
}