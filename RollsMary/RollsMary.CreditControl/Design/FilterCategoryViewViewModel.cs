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
	public class FilterCategoryViewViewModel : RollsMary.Base.ViewModel.ViewModelBase {

		public ObservableCollection<FilterCategoryModel> FilterCategoryList {
			get {
				return new ObservableCollection<FilterCategoryModel>() {
					new FilterCategoryModel() {
						wTitle = "新增個案",
						wRecordCnt = 138},
					new FilterCategoryModel() {
						wTitle = "過期無還款無約見",
						wRecordCnt = 44},
					new FilterCategoryModel() {
						wTitle = "跟進中",
						wRecordCnt = 509},
					new FilterCategoryModel() {
						wTitle = "方案到期",
						wRecordCnt = 1112},
					new FilterCategoryModel() {
						wTitle = "約見",
						wRecordCnt = 509}
				};
			}
		}
	}



}