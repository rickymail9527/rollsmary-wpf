using System;
using System.Data;


namespace RollsMary.Master.Model.EventArgs {
    public class BindableDataGridArgs : ResultsArgs {
        public BindableDataGridArgs(Exception ex)
            : base(ex) {
        }

        public BindableDataGridArgs(DataTable dt)
            : base(null) {
            _dataTable = dt;
        }

        private DataTable _dataTable;

        public DataTable DataTable {
            get { return _dataTable; }
        }
    }
}
