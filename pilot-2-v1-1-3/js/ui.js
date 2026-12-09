globalThis.MagnaUI = {
  render(screen, state) {
    const m = MagnaMaterials;
    const config = { duration: 'about 10 minutes', compensation: 'You will be paid $1.50 for your time and efforts.' };
    const showCheckReminder = state.reminder;
    const CHECKS = m.checks;
    const ATTENTION_QUESTION = m.attentionQuestion;
    const page = (content, classes = '') => `<section class="page ${classes}">${content}</section>`;
    const esc = value => String(value).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
    const { questionFor, questionBlock } = MagnaDesign;
function consent() {
    return page(`<div class="consent-card"><h1>Consent Form</h1>
      <p>Thank you for agreeing to take part in this study. We appreciate your time and effort. In this study, we will present you with fictional scenarios, and then we will ask you to answer a brief series of questions about those scenarios. The questions have no right or wrong answers-- we're just exploring features of human psychology in this research. ${esc(config.compensation)} We do not anticipate any risks from participating in this research. While you will not directly benefit from taking part in this research study, we hope society and the scientific community will benefit from the knowledge gained about human psychology and judgment.</p>
      <p>Your involvement should take ${esc(config.duration)}. Your participation is voluntary and you can stop at any time. If you consent to take part in this survey, please indicate so below. If not, simply close your browser window.</p>
      <p>The research data will be collected anonymously. We will not ask you to provide any personally identifiable information (such as an email-address, name, etc.) and will not be able to link your response to you. We anticipate that your participation in this survey presents no greater risk than everyday use of the Internet. Of course, please note that there is always the possible risk of intrusion by outside agents (i.e. hacking) whenever information is shared over the Internet. This study will run in your browser. Additionally, we will not ask for directly or indirectly identifiable information in the survey.</p>
      <p>If you have any questions about the research study, please contact Shaun Nichols (sbn44@cornell.edu) at Cornell University. If you have any questions or concerns regarding your rights as a subject in this study, you may contact the Institutional Review Board (IRB) for Human Participants at 607-255-5138 or access their website at <a href="http://www.irb.cornell.edu" target="_blank" rel="noopener">http://www.irb.cornell.edu</a>. You may also report your concerns or complaints anonymously through Ethicspoint online at <a href="http://www.hotline.cornell.edu" target="_blank" rel="noopener">www.hotline.cornell.edu</a> or by calling toll free at 1-866-293-3077. Ethicspoint is an independent organization that serves as a liaison between the University and the person bringing the complaint so that anonymity can be ensured.</p>
      <p>Taking part in this study is voluntary. You can stop at any time. Withdrawal or refusal to participate will not result in any penalty. You do not waive any legal rights or release any agent from liability for negligence by consenting to participate.</p>
      <p>If you consent to take part in this survey, please indicate so below:</p></div>
      <div class="consent-actions"><button id="consent-yes">I consent</button><button id="consent-no">I do NOT consent</button></div>`,'simple-page');
  }
function demographics() {
    return page(`<h1>About you</h1><p>You may leave any of these questions blank.</p><form id="demographics-form">
      <div class="field"><label for="age">Please indicate your age (in years). <span class="optional">(optional)</span></label><input type="number" id="age" name="age" min="18" max="120" step="1"><p class="optional">Enter a whole number from 18 to 120.</p></div>
      <div class="field"><label for="sex">Please indicate your sex.</label><select id="sex" name="sex"><option value="">Prefer not to answer</option><option>Male</option><option>Female</option><option>Other</option></select></div>
      <div class="field"><label for="ethnicity">What is your ethnicity? <span class="optional">(optional)</span></label><input id="ethnicity" name="ethnicity" type="text" autocomplete="off"></div>
      <button type="submit">Continue</button></form>`,'simple-page');
  }
function story(c){return `<div class="story-block"><strong class="read-instruction">Please read the following very carefully before answering any questions.</strong><article class="story" aria-label="Case narrative">${c.paragraphs.map(p=>`<p>${esc(p)}</p>`).join('')}</article></div>`}
function instructions(){return page(`<h1>Instructions</h1>${showCheckReminder?'<p class="notice" role="alert">One of your answers was incorrect. Please read the instructions again, then answer both questions.</p>':''}<p>In this study, you will read about legal cases involving civil suits. After each case, you will be asked about damages and how much each party’s conduct contributed to the harm.</p><p>The plaintiff is the party bringing the lawsuit and seeking damages. You will rate how strong your desire is to award compensatory damages to the plaintiff and punitive damages against the company. Compensatory damages compensate for harm and losses. Punitive damages punish the company being sued and discourage similar conduct.</p><p>When you're ready to begin, click Begin below.</p><button id="continue">Begin</button>`,'simple-page instructions-page')}
function comprehension(s){return page(`<p>${esc(CHECKS[s.stage].question)}</p><div class="consent-actions"><button id="check-yes">Yes</button><button id="check-no">No</button></div>`,'simple-page instructions-page')}
function scale(stage) {
  const { min, max, min_label, max_label } = m.scales[questionBlock(stage)];
  const selected = state.rating ?? null;
  const options = Array.from({ length: max - min + 1 }, (_, index) => {
    const value = index + min;
    const anchor = value === min ? ' — ' + min_label : value === max ? ' — ' + max_label : '';
    return `<label><input type="radio" name="rating" value="${value}" ${selected === value ? 'checked' : ''} aria-label="${value}${esc(anchor)}"><span>${value}</span></label>`;
  }).join('');
  return `<div class="rating-panel"><fieldset class="scale" aria-labelledby="question-text"><legend>Rating</legend><div class="scale-options">${options}</div><div class="scale-anchors"><span>${esc(min_label)}</span><span>${esc(max_label)}</span></div></fieldset><div class="rating-action"><button id="continue" ${selected === null ? 'disabled' : ''}>Continue</button></div></div>`;
}
function caseScreen(s) {
  const narrative = story(s.case);
  if (s.stage === 'read') return page(narrative + '<div class="story-action"><button id="continue">Continue</button></div>');
  const label = questionBlock(s.stage) === 'damages' ? 'Damages rating' : 'Causal contribution rating';
  return page(narrative + `<section class="question-card sentence-slot active" aria-label="${label}"><span class="sentence-text" id="question-text" tabindex="-1">${esc(questionFor(s.case, s.stage))}</span>${scale(s.stage)}</section>`);
}
function attentionCheck() {
  return page(`<p>${ATTENTION_QUESTION}</p><div class="consent-actions">
    <button id="attention-yes">Yes</button><button id="attention-no">No</button>
  </div>`, 'simple-page instructions-page');
}
function feedback(){return page('<h1>Feedback</h1><form id="feedback-form"><div class="field"><label for="feedback">Do you have any feedback about any part of this study? <span class="optional">(optional)</span></label><textarea id="feedback" name="feedback" rows="5"></textarea></div><button type="submit">Finish</button></form>','simple-page')}
    if (screen.case) return caseScreen(screen);
    if (CHECKS[screen.stage]) return comprehension(screen);
    const pages = { consent, instructions, attention_check: attentionCheck, demographics, feedback };
    return pages[screen.stage]();
  }
};
