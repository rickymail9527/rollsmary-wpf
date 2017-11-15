using RollsMary.Share.Global.Constants;
using System;
using System.ComponentModel;
using static RollsMary.Share.Global.Variable;

namespace RollsMary.Share.Models {

    public class TypeKeyTaskModel : INotifyPropertyChanged {

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

        private TaskType __taskType = TaskType.NORMAL;
        public TaskType TaskType {
            get {
                return __taskType;
            }
            set {
                __taskType = value;
                OnPropertyChanged("TaskType");
            }
        }

        private string __typeKey = "";

        public string TypeKey {
            get {
                return __typeKey;
            }
            set {
                __typeKey = value;
                OnPropertyChanged("TypeKey");
            }
        }

        private string __taskKey = "";

        public string TaskKey {
            get {
                return __taskKey;
            }
            set {
                __taskKey = value;
                OnPropertyChanged("TaskKey");
            }
        }

        private string __taskName = "";

        public string TaskName {
            get {
                return __taskName;
            }
            set {
                __taskName = value;
                OnPropertyChanged("TaskName");
            }
        }

        private bool __isInProgress;

        public bool IsInProgress {
            get {
                return __isInProgress;
            }
            set {
                __isInProgress = value;
                OnPropertyChanged("IsInProgress");
            }
        }

        private DateTime __lastUpdateDateTime = DateTime.Now;

        public DateTime LastUpdateDateTime {
            get {
                return __lastUpdateDateTime;
            }
            set {
                __lastUpdateDateTime = value;
                OnPropertyChanged("LastUpdateDateTime");
            }
        }

        private string __oriPageNamespace = "";

        public string OriPageNamespace {
            get { return __oriPageNamespace; }
            set {
                __oriPageNamespace = value;
                OnPropertyChanged("OriPageNamespace");
            }
        }

        private string __oriPageLibraryName = "";

        public string OriPageLibraryName {
            get { return __oriPageLibraryName; }
            set {
                __oriPageLibraryName = value;
                OnPropertyChanged("OriPageLibraryName");
            }
        }

        private string __targetPageNamespace = "";

        public string TargetPageNamespace {
            get { return __targetPageNamespace; }
            set {
                __targetPageNamespace = value;
                OnPropertyChanged("TargetPageNamespace");
            }
        }

        private string __targetPageLibraryName = "";

        public string TargetPageLibraryName {
            get { return __targetPageLibraryName; }
            set {
                __targetPageLibraryName = value;
                OnPropertyChanged("TargetPageLibraryName");
            }
        }

        private string __targetViewKey = "";

        public string TargetViewKey {
            get { return __targetViewKey; }
            set {
                __targetViewKey = value;
                OnPropertyChanged("TargetViewKey");
            }
        }

        private string __targetPageKey = "";

        public string TargetPageKey {
            get { return __targetPageKey; }
            set {
                __targetPageKey = value;
                OnPropertyChanged("TargetPageKey");
            }
        }

        private ActionType __targetActionType = ActionType.NONE;

        public ActionType TargetActionType {
            get { return __targetActionType; }
            set {
                __targetActionType = value;
                OnPropertyChanged("TargetActionType");
            }
        }

        private ModelBase __targetPageParam = null;

        public ModelBase TargetPageParam {
            get { return __targetPageParam; }
            set {
                __targetPageParam = value;
                OnPropertyChanged("TargetPageParam");
            }
        }

        private bool __isTargetPopup = false;

        public bool IsTargetPopup {
            get { return __isTargetPopup; }
            set {
                __isTargetPopup = value;
                OnPropertyChanged("IsTargetPopup");
            }
        }

        private string __targetRtnToken = "";

        public string TargetRtnToken {
            get { return __targetRtnToken; }
            set {
                __targetRtnToken = value;
                OnPropertyChanged("TargetRtnToken");
            }
        }

        private string __viewInstanceKey = null;
        public string ViewInstanceKey {
            get {
                return __viewInstanceKey;
            }
            set {
                __viewInstanceKey = value;
                OnPropertyChanged("ViewInstanceKey");
            }
        }

        private bool __removeAfterFinished = false;
        public bool RemoveAfterFinished {
            get {
                return __removeAfterFinished;
            }
            set {
                __removeAfterFinished = value;
                OnPropertyChanged("RemoveAfterFinished");
            }
        }
    }
}