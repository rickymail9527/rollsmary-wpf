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
	public class FilterLabelViewViewModel : RollsMary.Base.ViewModel.ViewModelBase {

		public ObservableCollection<FilterLabelModel> FilterLabelList {
			get {
				return new ObservableCollection<FilterLabelModel>() {
					new FilterLabelModel() {
						wTitle = "全部",
						wRecordCnt = 138},
					new FilterLabelModel() {
						wTitle = "方案達標",
						wRecordCnt = 44},
					new FilterLabelModel() {
						wTitle = "方案不達標",
						wRecordCnt = 509},
					new FilterLabelModel() {
						wTitle = "建議停M",
						wRecordCnt = 1112},
					new FilterLabelModel() {
						wTitle = "失聯",
						wRecordCnt = 509},
					new FilterLabelModel() {
						wTitle = "黑名單",
						wRecordCnt = 44},
					new FilterLabelModel() {
						wTitle = "月息綑綁",
						wRecordCnt = 509},
					new FilterLabelModel() {
						wTitle = "HOLD佣",
						wRecordCnt = 1112},
					new FilterLabelModel() {
						wTitle = "分期回款",
						wRecordCnt = 509}
				};
			}
		}
	}



}