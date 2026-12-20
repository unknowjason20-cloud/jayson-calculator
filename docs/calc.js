// Jayson Calculator — PWA engine, mirrors CalculatorEngine.swift behavior.
(function (global) {
  'use strict';
  var OPS = {
    '+': function (a, b) { return a + b; },
    '−': function (a, b) { return a - b; },
    '×': function (a, b) { return a * b; },
    '÷': function (a, b) { return b === 0 ? null : a / b; }
  };

  function format(v) {
    if (v === Math.round(v) && Math.abs(v) < 1e12) return String(Math.trunc(v));
    var s = String(Number(v.toPrecision(10)));
    return s;
  }

  function Calculator() { this.clearAll(); }

  Calculator.prototype.clearAll = function () {
    this.display = '0'; this.expression = '';
    this.accumulator = null; this.pendingOp = null;
    this.lastOp = null; this.lastOperand = null;
    this.typingNewNumber = true; this.isError = false;
  };
  Calculator.prototype.value = function () { return parseFloat(this.display) || 0; };
  Calculator.prototype.setError = function () {
    this.display = 'Error'; this.expression = 'Cannot divide by zero';
    this.accumulator = null; this.pendingOp = null;
    this.typingNewNumber = true; this.isError = true;
  };
  Calculator.prototype.inputDigit = function (d) {
    if (this.isError) this.clearAll();
    if (this.typingNewNumber) { this.display = d; this.typingNewNumber = false; return; }
    if (this.display.replace(/[^0-9]/g, '').length >= 12) return;
    this.display = this.display === '0' ? d : this.display + d;
  };
  Calculator.prototype.inputDecimal = function () {
    if (this.isError) this.clearAll();
    if (this.typingNewNumber) { this.display = '0.'; this.typingNewNumber = false; }
    else if (this.display.indexOf('.') === -1) this.display += '.';
  };
  Calculator.prototype.setOperation = function (op) {
    if (this.isError) return;
    if (this.accumulator !== null && this.pendingOp && !this.typingNewNumber) {
      var r = OPS[this.pendingOp](this.accumulator, this.value());
      if (r === null) return this.setError();
      this.accumulator = r; this.display = format(r);
    } else {
      this.accumulator = this.value();
    }
    this.pendingOp = op; this.typingNewNumber = true;
    this.expression = format(this.accumulator) + ' ' + op;
  };
  Calculator.prototype.equals = function () {
    if (this.isError) return;
    if (this.accumulator !== null && this.pendingOp) {
      var operand = this.value();
      var r = OPS[this.pendingOp](this.accumulator, operand);
      if (r === null) return this.setError();
      this.expression = format(this.accumulator) + ' ' + this.pendingOp + ' ' + format(operand) + ' =';
      this.lastOp = this.pendingOp; this.lastOperand = operand;
      this.display = format(r);
      this.accumulator = null; this.pendingOp = null; this.typingNewNumber = true;
    } else if (this.lastOp) {
      var base = this.value();
      var r2 = OPS[this.lastOp](base, this.lastOperand);
      if (r2 === null) return this.setError();
      this.expression = format(base) + ' ' + this.lastOp + ' ' + format(this.lastOperand) + ' =';
      this.display = format(r2); this.typingNewNumber = true;
    }
  };
  Calculator.prototype.toggleSign = function () {
    if (this.isError || this.value() === 0) return;
    this.display = this.display.charAt(0) === '-' ? this.display.slice(1) : '-' + this.display;
  };
  Calculator.prototype.percent = function () {
    if (this.isError) return;
    this.display = format(this.value() / 100); this.typingNewNumber = true;
  };
  Calculator.prototype.backspace = function () {
    if (this.isError) { this.clearAll(); return; }
    if (this.typingNewNumber) return;
    this.display = this.display.slice(0, -1);
    if (this.display === '' || this.display === '-') { this.display = '0'; this.typingNewNumber = true; }
  };
  Calculator.prototype.prettyDisplay = function () {
    if (this.isError) return this.display;
    var parts = this.display.split('.');
    var intVal = parseFloat(parts[0]);
    if (isNaN(intVal)) return this.display;
    var grouped = intVal.toLocaleString('en-US', { maximumFractionDigits: 0 });
    if (parts.length > 1) return grouped + '.' + parts[1];
    return grouped;
  };

  global.JaysonCalculator = Calculator;
  if (typeof module !== 'undefined' && module.exports) module.exports = Calculator;
})(typeof window !== 'undefined' ? window : globalThis);
