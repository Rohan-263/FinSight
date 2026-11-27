const Budget = (function () {
    let savedBudget = null;
    let loaded = false;
    let loading = false;
    let editing = false;
    let saving = false;

    function showBanner(message, isSuccess) {
        const el = document.getElementById('budget-banner');
        el.textContent = message;
        el.className = 'banner' + (isSuccess ? ' success' : '');
        el.hidden = false;
    }

    function hideBanner() {
        document.getElementById('budget-banner').hidden = true;
    }

    function setFormValues(budget) {
        document.getElementById('budget-period').value = budget.period_type;
        document.getElementById('budget-total').value = budget.total_amount;
        document.getElementById('budget-needs').value = budget.needs_pct;
        document.getElementById('budget-wants').value = budget.wants_pct;
        document.getElementById('budget-savings').value = budget.savings_pct;
    }

    function readFormValues() {
        return {
            period_type: document.getElementById('budget-period').value,
            total_amount: parseFloat(document.getElementById('budget-total').value),
            needs_pct: parseInt(document.getElementById('budget-needs').value, 10),
            wants_pct: parseInt(document.getElementById('budget-wants').value, 10),
            savings_pct: parseInt(document.getElementById('budget-savings').value, 10),
        };
    }

    function updatePctNote() {
        const needs = parseInt(document.getElementById('budget-needs').value, 10) || 0;
        const wants = parseInt(document.getElementById('budget-wants').value, 10) || 0;
        const savings = parseInt(document.getElementById('budget-savings').value, 10) || 0;
        const total = needs + wants + savings;
        const note = document.getElementById('pct-total-note');
        note.textContent = `Total: ${total}%` + (total !== 100 ? ' — must equal 100%' : '');
        note.className = 'pct-total-note ' + (total === 100 ? 'is-valid' : 'is-invalid');
        return total === 100;
    }

    function renderMode() {
        const form = document.getElementById('budget-form');
        const heading = document.getElementById('budget-heading');
        const description = document.getElementById('budget-description');
        const editButton = document.getElementById('edit-budget-btn');
        const cancelButton = document.getElementById('cancel-budget-btn');
        const submitButton = document.getElementById('budget-submit');
        const editable = loaded && !loading && !saving && (!savedBudget || editing);

        form.querySelectorAll('input, select').forEach((field) => {
            field.disabled = !editable;
        });

        if (loading) {
            heading.textContent = 'Loading budget…';
            description.textContent = 'Please wait while your saved budget loads.';
        } else if (!loaded) {
            heading.textContent = 'Budget unavailable';
            description.textContent = 'Your budget could not be loaded. Try opening this tab again.';
        } else if (!savedBudget) {
            heading.textContent = 'Create your budget';
            description.textContent = 'Set your first budget and split it across Needs, Wants and Savings.';
        } else if (editing) {
            heading.textContent = 'Edit your budget';
            description.textContent = 'Changes will update your current budget.';
        } else {
            heading.textContent = 'Your current budget';
            description.textContent = 'Your budget is saved. Choose Edit budget to make changes.';
        }

        editButton.hidden = !loaded || loading || saving || !savedBudget || editing;
        cancelButton.hidden = !loaded || loading || saving || !savedBudget || !editing;
        submitButton.hidden = !editable && !saving;
        submitButton.disabled = saving || !editable;
        submitButton.textContent = saving
            ? (savedBudget ? 'Saving changes…' : 'Creating…')
            : (savedBudget ? 'Save changes' : 'Create budget');
    }

    async function load() {
        if (loading || saving || editing) return;

        loading = true;
        loaded = false;
        hideBanner();
        renderMode();

        try {
            const res = await api.get('budget.php');
            savedBudget = res.budget ? {
                period_type: res.budget.period_type,
                total_amount: Number(res.budget.total_amount),
                needs_pct: Number(res.budget.needs_pct),
                wants_pct: Number(res.budget.wants_pct),
                savings_pct: Number(res.budget.savings_pct),
            } : null;

            if (savedBudget) {
                setFormValues(savedBudget);
            } else {
                document.getElementById('budget-form').reset();
            }
            loaded = true;
            updatePctNote();
        } catch (error) {
            showBanner(error.message);
        } finally {
            loading = false;
            renderMode();
        }
    }

    function initForm() {
        ['budget-needs', 'budget-wants', 'budget-savings'].forEach((id) => {
            document.getElementById(id).addEventListener('input', updatePctNote);
        });

        document.getElementById('edit-budget-btn').addEventListener('click', () => {
            editing = true;
            hideBanner();
            renderMode();
            document.getElementById('budget-total').focus();
        });

        document.getElementById('cancel-budget-btn').addEventListener('click', () => {
            if (savedBudget) setFormValues(savedBudget);
            editing = false;
            hideBanner();
            updatePctNote();
            renderMode();
        });

        document.getElementById('budget-form').addEventListener('submit', async (event) => {
            event.preventDefault();
            if (!loaded || loading || saving || (savedBudget && !editing)) return;

            hideBanner();
            if (!updatePctNote()) {
                showBanner('Needs, Wants and Savings percentages must add up to 100.');
                return;
            }

            const wasEditing = Boolean(savedBudget);
            const payload = readFormValues();
            saving = true;
            renderMode();

            try {
                await api.post('budget.php', payload);
                savedBudget = payload;
                editing = false;
                showBanner(wasEditing ? 'Budget updated.' : 'Budget created.', true);
            } catch (error) {
                showBanner(error.message);
            } finally {
                saving = false;
                renderMode();
            }
        });
    }

    initForm();
    renderMode();
    return { load };
})();

window.Budget = Budget;
