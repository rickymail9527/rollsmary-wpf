using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model {

    public class WeekScheduleModel : ModelBase {

        private UcDaySumScheduleViewModel _UcDaySumScheduleVM;
        public UcDaySumScheduleViewModel UcDaySumScheduleVM {
            get { return _UcDaySumScheduleVM; }
            set { _UcDaySumScheduleVM = value; }
        }



    }
}