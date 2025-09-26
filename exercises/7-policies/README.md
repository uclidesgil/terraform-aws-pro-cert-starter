## Ejercicio 7 – Políticas
- Usa OPA/Rego para validar que todos los recursos tengan tags `env` y `owner` y que las instancias sean de tipos permitidos.
- Integra la validación en pre-commit o pipeline (paso de `opa eval`).

**Criterios de éxito**
- Plan falla si faltan etiquetas o el tipo de instancia no es permitido.
