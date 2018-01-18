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
	public class FilterAmountViewViewModel : RollsMary.Base.ViewModel.ViewModelBase {

		public ObservableCollection<FilterAmountModel> FilterAmountList {
			get {
				return new ObservableCollection<FilterAmountModel>() {
					new FilterAmountModel() {
						wTitle = "全部",
						wRecordCnt = 138,
						wTotIOUAmountHKD= 12000000},
					new FilterAmountModel() {
						wTitle = "<500萬",
						wRecordCnt = 44,
						wTotIOUAmountHKD= 80000000},
					new FilterAmountModel() {
						wTitle = "501萬-1000萬",
						wRecordCnt = 509,
						wTotIOUAmountHKD= 1658990000},
					new FilterAmountModel() {
						wTitle = "1001萬-3000萬",
						wRecordCnt = 1112,
						wTotIOUAmountHKD= 600000000},
					new FilterAmountModel() {
						wTitle = "3001萬-5000萬",
						wRecordCnt = 509,
						wTotIOUAmountHKD= 1658990000},
					new FilterAmountModel() {
						wTitle = ">5000萬",
						wRecordCnt = 1112,
						wTotIOUAmountHKD= 600000000}
				};
			}
		}
	}



}