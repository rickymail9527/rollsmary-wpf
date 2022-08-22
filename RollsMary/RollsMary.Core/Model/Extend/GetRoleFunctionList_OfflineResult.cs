using System.Collections.ObjectModel;

namespace RollsMary.Core.CoreService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetRoleFunctionList_OfflineResult {
        private string __sort;
        private string __title;
        private string __funcCd;
        private bool __isSelected;
        private ObservableCollection<GetRoleFunctionList_OfflineResult> __children;
        private GetRoleFunctionList_OfflineResult __parentItem;

        public string Title {
            get { return __title; }
            set { __title = value; RaisePropertyChanged("Title"); }
        }

        public string FuncCd {
            get { return __funcCd; }
            set { __funcCd = value; RaisePropertyChanged("FuncCd"); }
        }

        public bool IsSelected {
            get { return __isSelected; }
            set { __isSelected = value; RaisePropertyChanged("IsSelected"); }
        }

        public GetRoleFunctionList_OfflineResult ParentItem {
            get { return __parentItem; }
            set { __parentItem = value; RaisePropertyChanged("ParentItem"); }
        }

        public ObservableCollection<GetRoleFunctionList_OfflineResult> Children {
            get { return __children ?? new ObservableCollection<GetRoleFunctionList_OfflineResult>(); }
            set { __children = value; RaisePropertyChanged("Children"); }
        }
    }
}