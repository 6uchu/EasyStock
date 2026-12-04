import { ArrowUpRight, Wallet } from 'lucide-react';
import { money } from '../../utils/formatters';
export function RightSlidePanel({ cash, budget, totalWeight, maxBudget, orderType, onOrderTypeChange, onRebalance }: { cash:number; budget:number; totalWeight:number; maxBudget:number; orderType:string; onOrderTypeChange:(value:string)=>void; onRebalance:()=>void }) {
  const weightsValid = Math.abs(totalWeight - 100) < 0.001;
  const budgetValid = budget > 0 && budget <= maxBudget;
  return <aside className="side-panel">
    <div className="side-title"><span className="wallet-icon"><Wallet size={18}/></span><h3>내 계좌 요약</h3><span className="live-dot"/></div>
    <p className="account-label">NAMUH · 종합매매</p>
    <div className="balance-block"><span>총 투자 자산</span><strong>{money(budget)}</strong><small><ArrowUpRight size={14}/> 오늘 +1.24%</small></div>
    <div className="cash-track"><i style={{width:`${Math.min(cash/budget*100,100)}%`}}/></div>
    <p className="cash-caption">현금 비중 <b>{(cash/budget*100).toFixed(1)}%</b></p>
    <div className="panel-divider"/>
    <label className="rebalance-field">주문 호가<select value={orderType} onChange={e=>onOrderTypeChange(e.target.value)}><option value="market">시장가</option><option value="close">종가</option></select></label>
    {!weightsValid && <p className="validation-note">계획 비중 합계가 100%여야 합니다 (현재: {totalWeight.toFixed(1)}%, {totalWeight<100?'부족':'초과'}: {Math.abs(100-totalWeight).toFixed(1)}%)</p>}
    {!budgetValid && <p className="validation-note">운용 예산은 1원 이상, 총 자산 이하로 설정해 주세요.</p>}
    <button className="primary-button" disabled={!weightsValid || !budgetValid} onClick={onRebalance}>리밸런싱 검토 <ArrowUpRight size={17}/></button>
    <p className="fine-print">제출 전 주문 수량과 예상 금액을 확인합니다.</p>
  </aside>;
}
