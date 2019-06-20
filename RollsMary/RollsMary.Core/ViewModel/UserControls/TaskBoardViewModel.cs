using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Core.Model;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;

namespace RollsMary.Core.ViewModel.UserControls {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class TaskBoardViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TaskBoardViewModel>(TypeKey);
        }

        #region private properties

        private List<TypeKeyTaskModel> __typeKeyTaskDataList = new List<TypeKeyTaskModel>();

        #endregion private properties

        //Constructor
        /// <summary>
        /// Initializes a new instance of the NavigateHistoryViewModel class.
        /// </summary>
        public TaskBoardViewModel() {
            NavigateTypeKeyTaskCommand = new RelayCommand<object>(OnNavigateTypeKeyTaskCommand);
        }

        #region commands

        public RelayCommand<object> NavigateTypeKeyTaskCommand { get; private set; }

        #endregion commands

        #region getters and setters
        private DateTime __taskLastUpdate = DateTime.Now;
        public DateTime TaskLastUpdate {
            get { return __taskLastUpdate; }
            set {
                __taskLastUpdate = value;
                //Always raise changed in this case
                RaisePropertyChanged("TaskLastUpdate");
            }
        }

        public List<TypeKeyTaskModel> TypeKeyTaskDataList {
            get { return __typeKeyTaskDataList; }
            set {
                Set(() => TypeKeyTaskDataList, ref __typeKeyTaskDataList, value);
            }
        }

        private RelayCommand<object> __popupCommand;
        public RelayCommand<object> PopupCommand {
            get {
                if (__popupCommand == null) {
                    __popupCommand = new RelayCommand<object>((param) => OpenPage(param));
                }
                return __popupCommand;
            }
        }

        private void OpenPage(object pValue) {
            if (pValue is object[]) {
                if ((pValue as object[]).Length == 2) {
                    Messenger.Default.Send(new TypeKeyTaskMessage() {
                        pTypeKey = ((pValue as object[]))[0].ToString(),
                        pTaskKey = ((pValue as object[]))[1].ToString()
                    });
                }
            }
        }

        #endregion getters and setters

        #region public functions

        #endregion public functions

        #region private functions

        private void OnNavigateTypeKeyTaskCommand(object pHistory) {
            if (pHistory is NavigateHistory) {
                RaisePropertyChanged("NavigateHistoryList");
            }
        }

        #endregion private functions
    }
}