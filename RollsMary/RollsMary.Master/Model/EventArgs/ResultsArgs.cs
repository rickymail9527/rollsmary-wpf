using System;

namespace RollsMary.Master.Model.EventArgs {
    public class ResultsArgs : System.EventArgs {
        public ResultsArgs(Exception ex) {
            _error = ex;
        }
        private Exception _error;

        public Exception Error {
            get { return _error; }
            set { _error = value; }
        }

        public bool HasError {
            get { return this._error != null; }
        }
    }
}
