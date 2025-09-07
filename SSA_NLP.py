from rapidfuzz import fuzz

def sim(user_input, openai_output):
    return fuzz.ratio(user_input,openai_output)

def sim_3(user_input, openai_output, mlmodel_output):
    sim_ai = fuzz.ratio(user_input,openai_output)
    sim_ml = fuzz.ratio(user_input,mlmodel_output)
    if sim_ai > sim_ml:
        return sim_ai, "openai"
    else:
        return sim_ml, "mlmodel"

