using System;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.Operate.OperateDbService {
    public partial class GetFollowStaffLstResult {
        public Visibility wVisByStatus {
            get {
                if (this.wStatus == "F") {
                    return Visibility.Visible;
                }
                return Visibility.Hidden;
            }
        }

        public ObservableCollection<string> wOperateTranNoLst {
            get {
                if (!String.IsNullOrWhiteSpace(this.wRefNo)) {
                    var refNolst = this.wRefNo.Substring(0, this.wRefNo.Length - 1).Split(',');
                    return new ObservableCollection<string>(refNolst);
                } else {
                    return new ObservableCollection<string>();
                }
            }
        }
    }
}
