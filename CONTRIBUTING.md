# Contributing to Cricket Analysis Platform

Thank you for your interest in contributing to Cricket Analysis Platform! We welcome contributions from the community.

## Getting Started

1. Fork the repository
2. Clone your fork locally
3. Create a new branch for your feature or bugfix
4. Make your changes
5. Test your changes thoroughly
6. Submit a pull request

## Development Setup

Please refer to the [README.md](README.md) for detailed setup instructions for:
- Backend (Python/Flask)
- Frontend (React/TypeScript)
- Mobile (Flutter)

## Code Style Guidelines

### Python (Backend)

- Follow [PEP 8](https://www.python.org/dev/peps/pep-0008/) style guide
- Use type hints where appropriate
- Write docstrings for functions and classes
- Maximum line length: 100 characters
- Use Black for code formatting: `black app/`
- Run linter: `flake8 app/`

### JavaScript/TypeScript (Frontend)

- Follow the project's ESLint configuration
- Use Prettier for code formatting
- Use functional components with hooks
- Write meaningful component and variable names
- Add JSDoc comments for complex functions

### Dart (Mobile)

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Run `flutter analyze` before committing
- Use `flutter format .` for code formatting
- Maximum line length: 80 characters

## Commit Message Guidelines

We follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

- `feat:` - New features
- `fix:` - Bug fixes
- `docs:` - Documentation changes
- `style:` - Code style changes (formatting, etc.)
- `refactor:` - Code refactoring
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks

Examples:
```
feat: add shot comparison feature
fix: resolve pose detection angle calculation bug
docs: update API documentation for analytics endpoint
```

## Testing Requirements

### Backend
- Write unit tests for new functions/classes
- Maintain or improve code coverage (target: >80%)
- Run all tests before submitting: `pytest`
- Test API endpoints with different scenarios

### Frontend
- Write unit tests for components
- Test user interactions
- Run tests: `npm test`
- Ensure components are accessible

### Mobile
- Write unit tests for business logic
- Write widget tests for UI components
- Run tests: `flutter test`

## Pull Request Process

1. **Update Documentation**
   - Update README.md if you change functionality
   - Add inline code comments for complex logic
   - Update API documentation if you modify endpoints

2. **Ensure Tests Pass**
   - All existing tests must pass
   - Add new tests for new features
   - Run the full test suite

3. **Code Review**
   - Your PR will be reviewed by maintainers
   - Address feedback and requested changes
   - Be responsive to comments

4. **Merge Requirements**
   - At least one approval from maintainers
   - All CI checks must pass
   - No merge conflicts
   - Up-to-date with main branch

## Reporting Bugs

When reporting bugs, please include:

- **Description**: Clear description of the bug
- **Steps to Reproduce**: Detailed steps to reproduce the issue
- **Expected Behavior**: What you expected to happen
- **Actual Behavior**: What actually happened
- **Environment**: OS, browser/device, versions
- **Screenshots**: If applicable
- **Error Messages**: Full error stack traces

Use the bug report template when creating an issue.

## Feature Requests

We welcome feature suggestions! When proposing features:

- Check if it's already been suggested
- Provide a clear use case
- Explain the expected behavior
- Consider backward compatibility
- Be open to discussion and feedback

## Code of Conduct

### Our Standards

- Be respectful and inclusive
- Welcome newcomers
- Accept constructive criticism
- Focus on what's best for the project
- Show empathy towards others

### Unacceptable Behavior

- Harassment or discriminatory language
- Trolling or insulting comments
- Personal or political attacks
- Publishing others' private information
- Unprofessional conduct

## Questions?

If you have questions about contributing:

- Check the [README.md](README.md) first
- Search existing issues
- Create a new issue with the "question" label
- Reach out to maintainers

## Recognition

Contributors will be recognized in:
- The project README
- Release notes
- Contributors page

Thank you for helping make Cricket Analysis Platform better!
