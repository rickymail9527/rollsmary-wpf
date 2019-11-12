using System;
using System.ComponentModel;
using System.Windows.Controls;

namespace RollsMary.Share.Models {
    public class LastDataGridSortingModel {
        public ListSortDirection? SortDirection { get; set; }

        public DataGridColumn DataGridColumn { get; set; }

        public string SortMemberPath { get; set; }

        public string SortingParam {
            get {
                string _sortingParam = string.Empty;
                if (string.IsNullOrEmpty(SortMemberPath)) {
                    return string.Empty;
                }
                if (SortDirection == System.ComponentModel.ListSortDirection.Descending) {
                    _sortingParam = String.Format("|{0}_DESC|", SortMemberPath);
                } else {
                    _sortingParam = String.Format("|{0}|", SortMemberPath);
                }
                return _sortingParam;
            }
        }
    }
}
