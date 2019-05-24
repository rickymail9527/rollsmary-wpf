using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.ViewModel;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.CreditControl.Model;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.CreditControl.Design {
	public class FilterDayViewViewModel : RollsMary.Base.ViewModel.ViewModelBase {

		public ObservableCollection<FilterDayModel> FilterDayList {
			get {
				return new ObservableCollection<FilterDayModel>() {
					new FilterDayModel() {
						wTitle = "無過期",
						wPercentage = 10,
						wRecordCnt = 138,
						wTotIOUAmountHKD= 12000000},
					new FilterDayModel() {
						wTitle = "少於30天",
						wPercentage = 20,
						wRecordCnt = 44,
						wTotIOUAmountHKD= 80000000},
					new FilterDayModel() {
						wTitle = "多於30天",
						wPercentage = 30,
						wRecordCnt = 509,
						wTotIOUAmountHKD= 1658990000},
					new FilterDayModel() {
						wTitle = "多於100天",
						wPercentage = 40,
						wRecordCnt = 1112,
						wTotIOUAmountHKD= 600000000}
				};
			}
		}
	}



}