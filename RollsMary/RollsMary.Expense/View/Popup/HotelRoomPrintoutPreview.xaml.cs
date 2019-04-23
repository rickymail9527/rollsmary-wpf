using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.View;
using RollsMary.Expense.Model.Messages;
using RollsMary.Expense.View.Ctrls;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Expense.View.Popup {
    /// <summary>
    /// Interaction logic for HotelRoomPrintoutPreview.xaml
    /// </summary>
    public partial class HotelRoomPrintoutPreview : BaseCore {


        public HotelRoomPrintoutPreview() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.HotelRoomPrintoutPreview(null);

            Messenger.Default.Register<List<HotelRoomItemModel>>(this, (lst) => {
                if (lst.Count == 1) {
                    ShowPrint(lst.First(), 1);
                } else {
                    ShowPrintLst(lst);
                }
            });


            InitializeComponent();


        }

        public HotelRoomPrintoutPreview(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.HotelRoomPrintoutPreview(pKey);

            Messenger.Default.Register<List<HotelRoomItemModel>>(this, (lst) => {
                if (lst.Count == 1) {
                    ShowPrint(lst.First(), 1);
                } else {
                    ShowPrintLst(lst);
                }
            });

            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.HotelRoomPrintoutPreview(null);
        }

        public void ShowPrint(HotelRoomItemModel pData, int pRowNum) {
            var _et = new HotelRoomItemModel();
            _et.wPrice = pData.wPrice * pData.wUnit;
            _et.wAgentCode = pData.wAgentCode;
            _et.wAgentCode_Old = (pData.wAgentCode_Old != pData.wAgentCode) ? pData.wAgentCode_Old : "";
            _et.wAgentCName = pData.wAgentCName;
            _et.wCustName = pData.wCustName;
            _et.wRoomNo = pData.wRoomNo;
            _et.wVoucherNo = pData.wVoucherNo;
            _et.wExpCName = pData.wExpCName;
            _et.wRoomCheckInDt = pData.wRoomCheckInDt;
            _et.wRoomDeptDt = pData.wRoomDeptDt;
            _et.wRemark = pData.wRemark;
            _et.wRoomBookDt = pData.wRoomBookDt;
            _et.wUpdCName = pData.wUpdCName;

            FirstRoom.DataContext = _et;
            int _rowHeight = 49;
            spPrintRoomDetailsContent.Margin = new Thickness() { Top = ((pRowNum == null) ? 0 : ((int)pRowNum - 1)) * _rowHeight, Left = 0 };
        }

        private void ShowPrintLst(List<HotelRoomItemModel> pLst) {
            var itemList = pLst;
            if (itemList.Count < 1)
                return;

            int _printCnt = itemList.Count;
            int _pageNum = 1;

            Int32.TryParse(tbPageNum.Text, out _pageNum);

            if (_pageNum <= 0)
                _pageNum = 1;

            int _start = 0;
            _start = 0 + (20 * (_pageNum - 1));

            spPrintList.Children.Clear();
            for (int idx = _start; idx < _start + 20; idx++) {
                if (idx >= _printCnt) {
                    break;
                }
                cfRoomPrintRecord _rec = new cfRoomPrintRecord();
                var _et = new HotelRoomItemModel();
                _et.wPrice = itemList[idx].wPrice * itemList[idx].wUnit;
                _et.wAgentCode = itemList[idx].wAgentCode;
                _et.wAgentCode_Old = (itemList[idx].wAgentCode_Old != itemList[idx].wAgentCode) ? itemList[idx].wAgentCode_Old : "";
                _et.wAgentCName = itemList[idx].wAgentCName;
                _et.wCustName = itemList[idx].wCustName;
                _et.wRoomNo = itemList[idx].wRoomNo;
                _et.wVoucherNo = itemList[idx].wVoucherNo;
                _et.wExpCName = itemList[idx].wExpCName;
                _et.wRoomCheckInDt = itemList[idx].wRoomCheckInDt;
                _et.wRoomDeptDt = itemList[idx].wRoomDeptDt;
                _et.wRemark = itemList[idx].wRemark;
                _et.wRoomBookDt = itemList[idx].wRoomBookDt;
                _et.wUpdCName = itemList[idx].wUpdCName;

                _rec.DataContext = _et;

                spPrintList.Children.Add(_rec);
            }

        }
    }
}
