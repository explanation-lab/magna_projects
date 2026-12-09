(() => {
  'use strict';
  const materials = MagnaMaterials;
  const damages = ['compensatory', 'punitive'];
  const causation = ['company_contribution', 'person_contribution'];
  const ratingStages = [...damages, ...causation];
  const careConditions = { not_careless: 'Not Careless', careless: 'Careless' };

  function caseFor(id, careCondition) {
    const { careless_paragraph, ...original } = materials.bank.find(c => c.id === id);
    const paragraphs = original.paragraphs.slice();
    if (careCondition === 'careless') paragraphs[2] = careless_paragraph;
    return { ...original, paragraphs, care_condition: careCondition };
  }

  function questionFor(c, stage) {
    return materials.questions[stage].replace('{plaintiff}', c.plaintiff)
      .replace('{company}', c.company).replaceAll('{person}', c.injured_person);
  }

  function questionBlock(stage) {
    return damages.includes(stage) ? 'damages' : 'causation';
  }

  function questionOrder(blockOrder) {
    return blockOrder === 'damages_first' ? [...damages, ...causation] : [...causation, ...damages];
  }

  function randomInt(n) {
    const numbers = new Uint32Array(1);
    const limit = Math.floor(4294967296 / n) * n;
    do { crypto.getRandomValues(numbers); } while (numbers[0] >= limit);
    return numbers[0] % n;
  }

  function shuffle(values) {
    const result = values.slice();
    for (let i = result.length - 1; i > 0; i--) {
      const j = randomInt(i + 1);
      [result[i], result[j]] = [result[j], result[i]];
    }
    return result;
  }

  function chooseOrders() {
    return {
      block_order: randomInt(2) === 0 ? 'damages_first' : 'causation_first',
      causation_order: 'company_first'
    };
  }

  function caseScreens(cases, order) {
    return cases.flatMap((c, index) =>
      ['read', ...order].map(stage => ({ stage, case: c, position: index + 1 })));
  }

  globalThis.MagnaDesign = {
    careConditions, ratingStages, caseFor, questionFor, questionBlock, questionOrder,
    randomInt, shuffle, chooseOrders, caseScreens
  };
})();
