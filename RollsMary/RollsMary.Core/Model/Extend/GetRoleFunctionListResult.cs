using System.Collections.ObjectModel;

namespace RollsMary.Core.CoreService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetRoleFunctionListResult {
        private string __sort;
        private string __title;
        private string __funcCd;
        private bool __isSelected;
        private ObservableCollection<GetRoleFunctionListResult> __children;
        private GetRoleFunctionListResult __parentItem;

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

        public GetRoleFunctionListResult ParentItem {
            get { return __parentItem; }
            set { __parentItem = value; RaisePropertyChanged("ParentItem"); }
        }

        public ObservableCollection<GetRoleFunctionListResult> Children {
            get { return __children ?? new ObservableCollection<GetRoleFunctionListResult>(); }
            set { __children = value; RaisePropertyChanged("Children"); }
        }
    }
}