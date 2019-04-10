
using System.Collections.Generic;
using System.Windows.Controls;

namespace RollsMary.Base.BaseService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetFlowSetResult {

        private bool __IsDisplay = true;
        
        public bool IsDisplay {
            get { return __IsDisplay; }
            set {
                if (!ReferenceEquals(__IsDisplay, value)) {
                    __IsDisplay = value;
                    this.RaisePropertyChanged("IsDisplay");
                }
            }
        }

        private string __Title;
        public string Title { get { return __Title; } set { __Title = value; this.RaisePropertyChanged("Title"); } }

        private List<object> __DataSet;
        public List<object> DataSet {
            get { return __DataSet; }
            set {
                if (!ReferenceEquals(__DataSet, value)) {
                    __DataSet = value;
                    this.RaisePropertyChanged("DataSet");
                }
            }
        }

        private GridView __DisplayView;
        public GridView DisplayView {
            get { return __DisplayView; }
            set {
                if (!ReferenceEquals(__DisplayView, value)) {
                    __DisplayView = value;
                    this.RaisePropertyChanged("DisplayView");
                }
            }
        }

        private char __wAlert = 'N';
        public char wAlert {
            get { return __wAlert; }
            set {
                if (!ReferenceEquals(__wAlert, value)) {
                    __wAlert = value;
                    this.RaisePropertyChanged("wAlert");
                }
            }
        }


    }
}